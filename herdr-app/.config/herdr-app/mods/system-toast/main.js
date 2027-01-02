// Forward Herdr notifications to the desktop notification daemon (Quickshell)
// via notify-send, then dismiss the in-app toast overlay immediately.

import { View, div } from "gpui-kit";
import { checking, closeOverlay, exec, props } from "herdr";

const URGENCY = {
  error: "critical",
  warning: "normal",
  success: "normal",
  info: "low",
};

export default class SystemToast extends View {
  init() {
    if (checking()) return;
    const p = props() ?? {};
    const title = p.title || "Herdr";
    const body = typeof p.body === "string" ? p.body : "";
    const args = ["-a", "Herdr", "-u", URGENCY[p.level] ?? "normal"];
    if (typeof p.timeout === "number" && p.timeout > 0) {
      args.push("-t", String(Math.round(p.timeout)));
    }
    args.push("--", title);
    if (body) args.push(body);

    // Launch notify-send before closing so the child process detaches cleanly.
    exec("notify-send", args).catch(() => {});
    if (p.overlay) closeOverlay(p.overlay);
  }

  render() {
    return div();
  }
}
