import Foundation
import UIKit
import WebKit
import Capacitor
import UserNotifications

/// HeartFundBridge — iOS counterpart of the Android shell's `AndroidBridge`
/// (lovefund/app-src/MainActivity.java). A document-start user script
/// (installed in `load()`) defines `window.AndroidBridge` with the exact
/// JS-facing names/signatures the shipped web core already calls, and proxies
/// them to the methods below. The web core is unmodified.
///
/// Parity map (see BUILD-RECORD-IOS.md for the full table):
///   saveTextFile / saveBlob  -> write to Documents + iOS share sheet
///   scheduleAlarm            -> one-shot UNTimeIntervalNotificationTrigger
///   cancelAlarm              -> removePendingNotificationRequests
///   notifStatus (sync on Android) -> cached status pushed by this plugin
///   requestNotifs            -> UNUserNotificationCenter.requestAuthorization
///   setCanBack               -> stored only (no hardware back on iOS)
@objc(HeartFundBridgePlugin)
public class HeartFundBridgePlugin: CAPPlugin, CAPBridgedPlugin, UNUserNotificationCenterDelegate {
    public let identifier = "HeartFundBridgePlugin"
    public let jsName = "HeartFundBridge"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "saveTextFile", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "saveBlob", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "scheduleAlarm", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "cancelAlarm", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "requestNotifs", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "syncStatus", returnType: CAPPluginReturnPromise)
    ]

    /// JS shim defining window.AndroidBridge + the Android shell's BLOB_SHIM
    /// (verbatim — it is the fleet's own code) + a safe-area inset probe.
    private static let shimJS = #"""
(function(){
  if (window.AndroidBridge) return;
  function plugin(){ return window.Capacitor && window.Capacitor.Plugins && window.Capacitor.Plugins.HeartFundBridge; }
  function callNative(name, opts){ var p = plugin(); if (p && p[name]) { try { var r = p[name](opts || {}); if (r && r.catch) r.catch(function(){}); } catch(e){} } }
  window.__hfNotifCache = 'prompt';
  window.__hfSetNotifStatus = function(s){ if (s) window.__hfNotifCache = s; };
  window.AndroidBridge = {
    saveTextFile: function(name, content){ callNative('saveTextFile', {name: name, content: content}); },
    saveBlob: function(b64, name){ callNative('saveBlob', {b64: b64, name: name}); },
    scheduleAlarm: function(id, delayMs, title, body){ callNative('scheduleAlarm', {id: id, delayMs: delayMs, title: title, body: body}); },
    cancelAlarm: function(id){ callNative('cancelAlarm', {id: id}); },
    setCanBack: function(b){ window.__hfCanBack = !!b; },
    notifStatus: function(){ callNative('syncStatus', {}); return window.__hfNotifCache || 'prompt'; },
    requestNotifs: function(){ callNative('requestNotifs', {}); }
  };
  (function(){function blobToB64(blob,cb){var r=new FileReader();r.onload=function(){cb(r.result.split(',')[1]);};r.readAsDataURL(blob);}document.addEventListener('click',function(e){var a=e.target.closest?e.target.closest('a[download]'):null;if(!a)return;var href=a.getAttribute('href')||'';if(href.indexOf('blob:')===0){e.preventDefault();fetch(href).then(function(r){return r.blob();}).then(function(b){blobToB64(b,function(b64){try{AndroidBridge.saveBlob(b64,a.getAttribute('download')||'export.txt');}catch(x){}});}).catch(function(){});}},true);})();
  function hfProbeInsets(){ try { var d=document.createElement('div'); d.style.cssText='position:fixed;top:0;left:0;width:0;visibility:hidden;padding-top:env(safe-area-inset-top,0px);padding-bottom:env(safe-area-inset-bottom,0px)'; (document.documentElement||document.body).appendChild(d); var cs=getComputedStyle(d); var t=parseFloat(cs.paddingTop)||0, b=parseFloat(cs.paddingBottom)||0; d.remove(); if (window.__setInsets) window.__setInsets(Math.round(t), Math.round(b)); } catch(e){} }
  document.addEventListener('DOMContentLoaded', hfProbeInsets);
  window.addEventListener('resize', hfProbeInsets);
  window.addEventListener('orientationchange', function(){ setTimeout(hfProbeInsets, 350); });
})();
"""#

    override public func load() {
        // Install the AndroidBridge shim at document start.
        if let webView = bridge?.webView {
            let script = WKUserScript(source: HeartFundBridgePlugin.shimJS,
                                      injectionTime: .atDocumentStart,
                                      forMainFrameOnly: true)
            webView.configuration.userContentController.addUserScript(script)
        }
        // Show the reminder banner even while the app is in the foreground,
        // like Android's posted notification.
        UNUserNotificationCenter.current().delegate = self

        NotificationCenter.default.addObserver(self, selector: #selector(appDidBecomeActive),
                                               name: UIApplication.didBecomeActiveNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(orientationChanged),
                                               name: UIDevice.orientationDidChangeNotification, object: nil)
        refreshNotifCache()
        // Insets settle after first layout; push the real values a few times.
        for delay in [0.5, 1.5, 3.0] {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in self?.pushInsets() }
        }
    }

    // MARK: - Shell pushes (Android: pushInsets / onResume)

    @objc private func appDidBecomeActive() {
        bridge?.webView?.evaluateJavaScript("window.__onNativeResume&&window.__onNativeResume()", completionHandler: nil)
        pushInsets()
        refreshNotifCache()
    }

    @objc private func orientationChanged() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in self?.pushInsets() }
    }

    private func pushInsets() {
        guard let webView = bridge?.webView else { return }
        let insets = webView.safeAreaInsets
        let js = "window.__setInsets&&window.__setInsets(\(Int(insets.top.rounded())),\(Int(insets.bottom.rounded())))"
        DispatchQueue.main.async { webView.evaluateJavaScript(js, completionHandler: nil) }
    }

    // MARK: - Notification status cache (Android notifStatus is synchronous)

    private func statusString(_ status: UNAuthorizationStatus) -> String {
        switch status {
        case .authorized, .provisional, .ephemeral: return "granted"
        case .denied: return "denied"
        default: return "prompt"
        }
    }

    private func refreshNotifCache() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            let s = self.statusString(settings.authorizationStatus)
            let js = "window.__hfSetNotifStatus&&window.__hfSetNotifStatus(\"\(s)\")"
            DispatchQueue.main.async { self.bridge?.webView?.evaluateJavaScript(js, completionHandler: nil) }
        }
    }

    @objc func syncStatus(_ call: CAPPluginCall) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            let s = self.statusString(settings.authorizationStatus)
            let js = "window.__hfSetNotifStatus&&window.__hfSetNotifStatus(\"\(s)\")"
            DispatchQueue.main.async { self.bridge?.webView?.evaluateJavaScript(js, completionHandler: nil) }
            call.resolve(["status": s])
        }
    }

    // MARK: - File export (Android: write to app Downloads + toast)

    private func sanitize(_ name: String?) -> String {
        let raw = (name ?? "").trimmingCharacters(in: .whitespaces)
        let safe = raw.replacingOccurrences(of: "[^A-Za-z0-9._-]", with: "_", options: .regularExpression)
        return safe.isEmpty ? "heartfund-export.txt" : safe
    }

    private func writeExport(name: String?, data: Data, call: CAPPluginCall) {
        let fileName = sanitize(name)
        do {
            let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let url = docs.appendingPathComponent(fileName)
            try data.write(to: url, options: .atomic)
            DispatchQueue.main.async {
                let sheet = UIActivityViewController(activityItems: [url], applicationActivities: nil)
                sheet.popoverPresentationController?.sourceView = self.bridge?.viewController?.view
                self.bridge?.viewController?.present(sheet, animated: true, completion: nil)
                call.resolve(["saved": fileName])
            }
        } catch {
            call.reject("export failed: \(error.localizedDescription)")
        }
    }

    @objc func saveTextFile(_ call: CAPPluginCall) {
        let content = call.getString("content") ?? ""
        writeExport(name: call.getString("name"), data: Data(content.utf8), call: call)
    }

    @objc func saveBlob(_ call: CAPPluginCall) {
        guard let b64 = call.getString("b64"), let data = Data(base64Encoded: b64) else {
            call.reject("saveBlob: invalid base64 payload")
            return
        }
        writeExport(name: call.getString("name"), data: data, call: call)
    }

    // MARK: - Daily-mission reminder (Android: one-shot AlarmManager, re-armed by the app)

    @objc func scheduleAlarm(_ call: CAPPluginCall) {
        let id = call.getInt("id") ?? 7001
        let delayMs = call.getDouble("delayMs") ?? 0
        let content = UNMutableNotificationContent()
        content.title = call.getString("title") ?? "HeartFund"
        content.body = call.getString("body") ?? ""
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(delayMs / 1000.0, 1.0), repeats: false)
        let request = UNNotificationRequest(identifier: "hf-alarm-\(id)", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error { call.reject("scheduleAlarm failed: \(error.localizedDescription)") }
            else { call.resolve() }
        }
    }

    @objc func cancelAlarm(_ call: CAPPluginCall) {
        let id = call.getInt("id") ?? 7001
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["hf-alarm-\(id)"])
        call.resolve()
    }

    @objc func requestNotifs(_ call: CAPPluginCall) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            self.refreshNotifCache()
            call.resolve(["granted": granted])
        }
    }

    // MARK: - UNUserNotificationCenterDelegate

    public func userNotificationCenter(_ center: UNUserNotificationCenter,
                                       willPresent notification: UNNotification,
                                       withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        if #available(iOS 14.0, *) { completionHandler([.banner, .list, .sound]) }
        else { completionHandler([.alert, .sound]) }
    }
}
