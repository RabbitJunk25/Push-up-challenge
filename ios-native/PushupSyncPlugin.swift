import Capacitor
import WidgetKit

/// Lets the web app read and write the shared check-ins, and refreshes the widget.
@objc(PushupSyncPlugin)
public class PushupSyncPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "PushupSyncPlugin"
    public let jsName = "PushupSync"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "setDone", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "getDone", returnType: CAPPluginReturnPromise),
    ]

    @objc func setDone(_ call: CAPPluginCall) {
        let days = call.getArray("done", String.self) ?? []
        Shared.save(Set(days))
        WidgetCenter.shared.reloadAllTimelines()
        call.resolve()
    }

    @objc func getDone(_ call: CAPPluginCall) {
        call.resolve(["done": Array(Shared.done()).sorted()])
    }
}
