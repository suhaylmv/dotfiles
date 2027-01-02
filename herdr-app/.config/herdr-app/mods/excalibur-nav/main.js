// Navigation helpers, modal popups, and post-reboot CLI agent session recovery.
// Keep self-contained (no relative ./ imports): herdr-app's loader rejects
// relative imports whose Stow symlink targets resolve outside ~/.config/herdr-app/mods/.

import { View, div } from "gpui-kit";
import { h_flex } from "gpui-base";
import {
  agents,
  checking,
  closeOverlay,
  exec,
  focused,
  hc,
  home,
  machines,
  nextCommand,
  notify,
  openOverlay,
  panes,
  props,
  readTextFile,
  run,
  spaces,
  terminals,
  theme,
} from "herdr";

const PRIORITY = { blocked: 3, done: 2, working: 1, idle: 0 };

const RESUME_CMD = {
  // Leading space keeps auto-resumed commands out of zsh history (hist_ignore_space).
  agy: (id) => ` agy --resume ${id}`,
  claude: (id) => ` claude --resume ${id}`,
  codex: (id) => ` codex resume --no-daemon ${id}`,
};

const SAFE_ID = /^[A-Za-z0-9._-]+$/;
const SHELL_NAMES = new Set(["zsh", "bash", "fish", "sh", "dash", "ksh", "nu", "xonsh"]);
const STAGGER_MS = 350;
const SETTLE_MS = 1200;
const READY_POLL_MS = 400;
const READY_TIMEOUT_MS = 8000;
const CLEAR_DELAY_MS = 1500;

function basename(path) {
  if (!path) return "";
  const trimmed = path.replace(/\/+$/, "");
  return trimmed.split("/").pop() || trimmed;
}

function isShellForeground(t) {
  if (t.status) return false;
  const fg = t.foreground?.name;
  return !fg || SHELL_NAMES.has(fg);
}

function isRunningAgent(t) {
  if (t.status) return true;
  const fg = t.foreground?.name;
  return Boolean(fg && !SHELL_NAMES.has(fg));
}

function isRecoverable(t, currentBoot, { manual = false } = {}) {
  if (!t || t.state !== "live") return false;
  if (!t.address || t.address.includes("/")) return false;
  const labels = t.labels ?? {};
  const agent = labels["excalibur.agent"];
  const session = labels["excalibur.session"];
  if (!agent || !RESUME_CMD[agent]) return false;
  if (!session || !SAFE_ID.test(session)) return false;
  if (!isShellForeground(t)) return false;
  if (manual) return true;

  // Auto-resume only when the terminal's shell was recreated after a reboot or core stop.
  const recordedBoot = labels["excalibur.boot"];
  const recordedPid = labels["excalibur.pid"];
  if (currentBoot && recordedBoot && recordedBoot !== currentBoot) return true;
  if (t.pid && recordedPid && String(t.pid) !== recordedPid) return true;
  return false;
}

async function writeMarker(addr, fingerprint) {
  await exec("sh", [
    "-c",
    'dir="${XDG_RUNTIME_DIR:-/tmp}/herdr-resume"; mkdir -p "$dir" && printf "%s\\n" "$2" > "$dir/$1"',
    "_",
    addr,
    fingerprint,
  ]).catch(() => {});
}

async function clearTerminalLabels(addr) {
  await hc([
    "label",
    addr,
    "excalibur.agent=",
    "excalibur.session=",
    "excalibur.boot=",
    "excalibur.pid=",
  ]).catch(() => {});
  await exec("sh", [
    "-c",
    'rm -f "${XDG_RUNTIME_DIR:-/tmp}/herdr-resume/$1"',
    "_",
    addr,
  ]).catch(() => {});
}

class SessionRecovery {
  constructor() {
    this.bootId = "";
    this.ready = false;
    this.recovering = false;
    this.scheduled = false;
    this.attempted = new Set();
    // Tracks terminals observed running an agent in this boot so clean exits
    // back to a shell (including `+` menu launches) clear stale labels.
    this.seenActive = new Map();
    this.pendingClear = new Set();
  }

  start(cx) {
    cx.spawn(async (cx) => {
      this.bootId = (await readTextFile("/proc/sys/kernel/random/boot_id").catch(() => null))?.trim() ?? "";

      let waited = 0;
      while (waited < READY_TIMEOUT_MS) {
        const local = machines().find((m) => m.name === null);
        if (local?.layout === "ready") break;
        await cx.sleep(READY_POLL_MS);
        waited += READY_POLL_MS;
      }

      await cx.sleep(SETTLE_MS);
      this.ready = true;
      await this.recover(cx, { manual: false });
    });
  }

  observe(cx) {
    if (!this.ready) return;
    let hasNewCandidate = false;

    for (const t of terminals()) {
      if (!t || t.state !== "live" || !t.address || t.address.includes("/")) continue;
      const labels = t.labels ?? {};
      const hasResume = Boolean(labels["excalibur.agent"] && labels["excalibur.session"]);
      if (!hasResume) {
        this.seenActive.delete(t.address);
        continue;
      }

      const sameShell =
        (!this.bootId || labels["excalibur.boot"] === this.bootId) &&
        (!t.pid || labels["excalibur.pid"] === String(t.pid));

      if (sameShell && isRunningAgent(t)) {
        this.seenActive.set(t.address, t.pid ?? 0);
      } else if (
        sameShell &&
        t.foreground?.name &&
        SHELL_NAMES.has(t.foreground.name) &&
        !t.status &&
        this.seenActive.get(t.address) === (t.pid ?? 0) &&
        !this.pendingClear.has(t.address)
      ) {
        this.scheduleClear(cx, t.address, t.pid ?? 0);
      } else if (!this.attempted.has(`${t.address}:${t.pid ?? 0}`) && isRecoverable(t, this.bootId, { manual: false })) {
        hasNewCandidate = true;
      }
    }

    if (hasNewCandidate && !this.recovering && !this.scheduled) {
      this.scheduled = true;
      cx.spawn(async (cx) => {
        try {
          await cx.sleep(SETTLE_MS);
          await this.recover(cx, { manual: false });
        } finally {
          this.scheduled = false;
        }
      });
    }
  }

  scheduleClear(cx, addr, pid) {
    this.pendingClear.add(addr);
    cx.spawn(async (cx) => {
      try {
        await cx.sleep(CLEAR_DELAY_MS);
        const live = terminals().find((x) => x.address === addr);
        if (!live || live.state !== "live" || (live.pid ?? 0) !== pid) return;
        const labels = live.labels ?? {};
        if (!labels["excalibur.agent"] || labels["excalibur.pid"] !== String(pid)) return;
        if (live.status || !live.foreground?.name || !SHELL_NAMES.has(live.foreground.name)) return;
        this.seenActive.delete(addr);
        await clearTerminalLabels(addr);
      } finally {
        this.pendingClear.delete(addr);
      }
    });
  }

  async recover(cx, { manual = false } = {}) {
    if (this.recovering) {
      if (manual) notify({ title: "Session recovery already running", level: "info" });
      return;
    }
    this.recovering = true;
    try {
      if (!this.bootId) {
        this.bootId = (await readTextFile("/proc/sys/kernel/random/boot_id").catch(() => null))?.trim() ?? "";
      }

      const candidates = terminals().filter((t) => {
        if (!isRecoverable(t, this.bootId, { manual })) return false;
        if (!manual && this.attempted.has(`${t.address}:${t.pid ?? 0}`)) return false;
        return true;
      });

      if (!candidates.length) {
        if (manual) notify({ title: "No agent sessions to recover", level: "info" });
        return;
      }

      const resumed = [];
      const failed = [];

      for (let i = 0; i < candidates.length; i++) {
        const target = candidates[i];
        const live = terminals().find((x) => x.address === target.address);
        if (!isRecoverable(live, this.bootId, { manual })) continue;

        const labels = live.labels ?? {};
        const agent = labels["excalibur.agent"];
        const session = labels["excalibur.session"];
        const name = `${labels.where || live.address} (${agent})`;
        const attemptKey = `${live.address}:${live.pid ?? 0}`;
        this.attempted.add(attemptKey);

        try {
          // Stamp current boot/pid and marker before sending so clean exits clear labels
          // and reopening herdr-app without a reboot won't re-trigger recovery.
          await hc([
            "label",
            live.address,
            `excalibur.boot=${this.bootId}`,
            `excalibur.pid=${live.pid ?? 0}`,
          ]);
          await writeMarker(live.address, `${agent}:${session}:${this.bootId}`);

          const res = await hc(["send", live.address, RESUME_CMD[agent](session)]);
          if (res.code === 0) {
            resumed.push(name);
          } else {
            failed.push(name);
          }
        } catch {
          failed.push(name);
        }

        if (i + 1 < candidates.length) {
          await cx.sleep(STAGGER_MS);
        }
      }

      if (resumed.length) {
        const noun = resumed.length === 1 ? "agent session" : "agent sessions";
        const title = failed.length
          ? `Resumed ${resumed.length} ${noun} (${failed.length} failed)`
          : `Resumed ${resumed.length} ${noun}`;
        const body =
          resumed.slice(0, 6).join(", ") +
          (resumed.length > 6 ? `, +${resumed.length - 6} more` : "");
        notify({ title, body, level: failed.length ? "warning" : "info" });
      } else if (failed.length) {
        notify({
          title: `Failed to resume ${failed.length} agent session(s)`,
          body: failed.slice(0, 4).join(", "),
          level: "warning",
        });
      }
    } finally {
      this.recovering = false;
    }
  }
}

export default class ExcaliburNav extends View {
  init(_props, cx) {
    const p = props() ?? {};
    if (p.popup) {
      this.popup = p;
      return;
    }

    this.currentPane = focused()?.pane ?? null;
    this.previousPane = null;
    this.openPopup = null;
    this.recovery = new SessionRecovery();

    if (checking()) return;
    this.recovery.start(cx);
    cx.spawn(async (cx) => {
      for (;;) {
        const cmd = await nextCommand();
        await this.handleCommand(cmd, cx);
      }
    });
  }

  async close() {
    if (!this.popup?.terminal) return;
    const addr = this.popup.terminal;
    if (terminals().some((t) => t.address === addr && t.state === "live")) {
      run("terminal.kill", { terminal: addr });
    }
  }

  async handleCommand(cmd, cx) {
    switch (cmd) {
      case "cycle_pane_next":
        this.cyclePane(1);
        break;
      case "cycle_pane_prev":
        this.cyclePane(-1);
        break;
      case "last_pane":
        this.focusLastPane();
        break;
      case "open_notification_target":
        this.openNotificationTarget();
        break;
      case "popup_yazi":
        await this.togglePopup("yazi");
        break;
      case "popup_lazygit":
        await this.togglePopup("lazygit");
        break;
      case "recover_sessions":
        await this.recovery.recover(cx, { manual: true });
        break;
    }
  }

  cyclePane(delta) {
    const f = focused();
    if (!f?.tab) return;
    const list = panes().filter((p) => p.tab === f.tab);
    if (list.length < 2) return;
    const idx = Math.max(0, list.findIndex((p) => p.pane === f.pane));
    const target = list[(idx + delta + list.length) % list.length];
    run("pane.focus", { pane: target.pane });
  }

  focusLastPane() {
    const all = panes();
    const target = this.previousPane ? all.find((p) => p.pane === this.previousPane) : null;
    if (!target) {
      this.cyclePane(1);
      return;
    }
    run("pane.focus", { pane: target.pane });
  }

  openNotificationTarget() {
    const list = agents();
    if (!list.length) return;
    const candidates = list.filter((a) => !a.focused);
    const pool = candidates.length ? candidates : list;
    pool.sort((a, b) => (PRIORITY[b.status] ?? 0) - (PRIORITY[a.status] ?? 0) || (b.seq ?? 0) - (a.seq ?? 0));
    run("agent.focus", { terminal: pool[0].address });
  }

  async togglePopup(program) {
    if (this.openPopup) {
      const prev = this.openPopup;
      this.openPopup = null;
      const alive = terminals().some((t) => t.address === prev.terminal && t.state === "live");
      if (alive) {
        closeOverlay(prev.overlay);
        if (prev.program === program) return;
      }
    }

    const f = focused();
    const activeSpace = spaces().find((s) => s.id === f?.space) ?? spaces().find((s) => s.active);
    const activePane = panes().find((p) => p.focused) ?? panes().find((p) => p.tab === f?.tab);
    const cwd = f?.cwd || activePane?.cwd || activeSpace?.folder || home();
    const machine = activeSpace?.machine ?? null;

    // On local spaces, launch in a floating Ghostty window via float-tui for native GPU speed.
    // Detach stdio in a subshell so exec() returns immediately instead of timing out at 30s.
    if (!machine) {
      const title = program[0].toUpperCase() + program.slice(1);
      const args = cwd ? ["--cwd", cwd, program, title, program] : [program, title, program];
      exec("sh", ["-c", 'float-tui "$@" </dev/null >/dev/null 2>&1 &', "_", ...args]).catch((e) => {
        notify({ title: `Failed to start ${program}`, body: String(e?.message ?? e), level: "error" });
      });
      return;
    }

    const args = ["run", "--json", "--bg", "--no-parent", "--no-notify", "--rm", "--on", machine];
    if (cwd) args.push("--cwd", cwd);
    args.push("--", program);

    try {
      const res = await hc(args);
      if (res.code !== 0) {
        notify({ title: `Failed to start ${program}`, body: (res.stderr || res.stdout || "").trim(), level: "error" });
        return;
      }
      const { address } = JSON.parse(res.stdout);
      const overlay = openOverlay({
        kind: "dialog",
        width: 0.85,
        height: 0.85,
        layout: {
          id: "popup-root",
          type: "column",
          resizable: false,
          children: [
            {
              id: "popup-bar",
              type: "block",
              size: { px: 28 },
              content: {
                mod: "excalibur-nav",
                props: { popup: true, title: program, cwd, terminal: address },
              },
            },
            {
              id: "popup-term",
              type: "block",
              content: { terminal: address },
            },
          ],
        },
      });
      this.openPopup = { program, overlay, terminal: address };
    } catch (e) {
      notify({ title: `Failed to start ${program}`, body: String(e?.message ?? e), level: "error" });
    }
  }

  renderPopupBar() {
    const t = theme();
    const p = this.popup;
    const dir = basename(p.cwd);
    return h_flex()
      .size_full()
      .px(12)
      .gap(8)
      .items_center()
      .bg(t.surface)
      .border_b(1)
      .border_color(t.border)
      .text_size(12)
      .child(div().font_semibold().text_color(t.foreground).child(p.title ?? ""))
      .when(Boolean(dir), (el) => el.child(div().truncate().text_color(t.dim).child(dir)))
      .child(div().flex_1())
      .child(
        div()
          .id("excalibur-popup-close")
          .px(6)
          .py(2)
          .rounded(5)
          .text_color(t.muted)
          .cursor_pointer()
          .hover((s) => s.bg(t.hover).text_color(t.foreground))
          .on_click(() => closeOverlay(props().overlay))
          .child("✕"),
      );
  }

  render(cx) {
    if (this.popup) return this.renderPopupBar();
    const cur = focused()?.pane ?? null;
    if (cur && cur !== this.currentPane) {
      this.previousPane = this.currentPane;
      this.currentPane = cur;
    }
    if (!checking()) this.recovery.observe(cx);
    return div().size_full();
  }
}
