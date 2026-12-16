#!/usr/bin/env node
/**
 * Opt-in Android Emulator E2E smoke test for scid-web.
 *
 * Drives real Android Chrome inside an AVD via ADB + Chrome DevTools Protocol
 * (zero extra npm dependencies; requires Node >= 22, adb, and an Android AVD).
 *
 * Usage:
 *   cd web && npm run test:android
 *   node ./scripts/test-android-emulator.mjs [--avd <name>] [--port 18780] [--screenshots <dir>]
 */

import assert from "node:assert/strict";
import { execFileSync, spawn } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import process from "node:process";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const WEB_ROOT = path.resolve(__dirname, "..");
const REPO_ROOT = path.resolve(WEB_ROOT, "..");

function parseArgs(argv) {
  const opts = {
    avd: process.env.ANDROID_AVD || "",
    port: Number(process.env.SCID_TEST_PORT || 18780),
    cdpPort: Number(process.env.ANDROID_CDP_PORT || 19223),
    url: process.env.SCID_TEST_URL || "",
    dbDir: process.env.SCID_TEST_DB_DIR || "",
    screenshotsDir: process.env.ANDROID_SCREENSHOTS_DIR || "",
    headless: process.env.ANDROID_HEADLESS !== "0",
  };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a === "--avd" && argv[i + 1]) opts.avd = argv[++i];
    else if (a === "--port" && argv[i + 1]) opts.port = Number(argv[++i]);
    else if (a === "--cdp-port" && argv[i + 1]) opts.cdpPort = Number(argv[++i]);
    else if (a === "--url" && argv[i + 1]) opts.url = argv[++i];
    else if (a === "--db-dir" && argv[i + 1]) opts.dbDir = argv[++i];
    else if (a === "--screenshots" && argv[i + 1]) opts.screenshotsDir = argv[++i];
    else if (a === "--gui") opts.headless = false;
    else if (a === "-h" || a === "--help") {
      console.log(
        "Usage: node scripts/test-android-emulator.mjs [--avd <name>] [--port 18780] [--cdp-port 19223] [--url <url>] [--db-dir <dir>] [--screenshots <dir>] [--gui]",
      );
      process.exit(0);
    }
  }
  return opts;
}

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

function findAdb() {
  const candidates = [
    process.env.ADB_BIN,
    path.join(process.env.ANDROID_HOME || "", "platform-tools", "adb"),
    path.join(process.env.ANDROID_SDK_ROOT || "", "platform-tools", "adb"),
    path.join(os.homedir(), "Android", "Sdk", "platform-tools", "adb"),
    "adb",
  ].filter(Boolean);
  for (const bin of candidates) {
    try {
      execFileSync(bin, ["version"], { stdio: "ignore" });
      return bin;
    } catch {
      // try next
    }
  }
  throw new Error("adb not found. Install Android platform-tools or set ADB_BIN.");
}

function findEmulatorBin() {
  const candidates = [
    process.env.ANDROID_EMULATOR_BIN,
    path.join(process.env.ANDROID_HOME || "", "emulator", "emulator"),
    path.join(process.env.ANDROID_SDK_ROOT || "", "emulator", "emulator"),
    path.join(os.homedir(), "Android", "Sdk", "emulator", "emulator"),
    "emulator",
  ].filter(Boolean);
  for (const bin of candidates) {
    try {
      if (bin === "emulator" || fs.existsSync(bin)) {
        execFileSync(bin, ["-version"], { stdio: "ignore" });
        return bin;
      }
    } catch {
      // try next
    }
  }
  throw new Error("Android emulator binary not found. Set ANDROID_HOME or ANDROID_EMULATOR_BIN.");
}

function adb(adbBin, args, opts = {}) {
  return execFileSync(adbBin, args, {
    encoding: "utf8",
    stdio: ["ignore", "pipe", "pipe"],
    ...opts,
  }).trim();
}

function listOnlineEmulators(adbBin) {
  const out = adb(adbBin, ["devices"]);
  return out
    .split("\n")
    .slice(1)
    .map((l) => l.trim().split(/\s+/))
    .filter((parts) => parts.length >= 2 && parts[1] === "device" && parts[0].startsWith("emulator-"))
    .map((parts) => parts[0]);
}

function getEmulatorAvdName(adbBin, serial) {
  try {
    const out = adb(adbBin, ["-s", serial, "emu", "avd", "name"]);
    return out.split("\n")[0]?.trim() || "";
  } catch {
    return "";
  }
}

async function waitForBoot(adbBin, serial, timeoutMs = 120_000) {
  const deadline = Date.now() + timeoutMs;
  while (Date.now() < deadline) {
    try {
      const val = adb(adbBin, ["-s", serial, "shell", "getprop", "sys.boot_completed"]);
      if (val === "1") return;
    } catch {
      // device still booting
    }
    await sleep(1000);
  }
  throw new Error(`Timed out waiting for Android device ${serial} to boot`);
}

async function ensureEmulator(adbBin, opts) {
  const existing = listOnlineEmulators(adbBin);
  if (existing.length > 0) {
    const matched = opts.avd
      ? existing.find((s) => getEmulatorAvdName(adbBin, s) === opts.avd)
      : existing[0];
    if (matched) {
      await waitForBoot(adbBin, matched);
      console.log(`[android-test] Reusing connected emulator ${matched}`);
      return { serial: matched, child: null };
    }
  }
  const existingSet = new Set(existing);

  const emuBin = findEmulatorBin();
  let avd = opts.avd;
  if (!avd) {
    const avds = execFileSync(emuBin, ["-list-avds"], { encoding: "utf8" })
      .split("\n")
      .map((s) => s.trim())
      .filter(Boolean);
    if (avds.length === 0) {
      throw new Error("No Android Virtual Devices configured. Create an AVD first.");
    }
    avd = avds[0];
  }

  console.log(`[android-test] Booting AVD ${avd} (${opts.headless ? "headless" : "gui"})...`);
  const args = ["-avd", avd, "-no-boot-anim", "-no-snapshot-save"];
  if (opts.headless) args.push("-no-window", "-no-audio");
  const env = { ...process.env };
  if (!opts.headless && !env.QT_QPA_PLATFORM) env.QT_QPA_PLATFORM = "xcb";
  const child = spawn(emuBin, args, { stdio: "ignore", env });
  let bootedSerial = null;
  try {
    const deadline = Date.now() + 120_000;
    while (Date.now() < deadline) {
      if (child.exitCode !== null) {
        throw new Error(`Emulator exited prematurely with code ${child.exitCode}`);
      }
      const serial = listOnlineEmulators(adbBin).find((s) => !existingSet.has(s));
      if (serial) {
        bootedSerial = serial;
        await waitForBoot(adbBin, serial);
        console.log(`[android-test] AVD ${avd} booted on ${serial}`);
        return { serial, child };
      }
      await sleep(1000);
    }
    throw new Error(`Timed out waiting for AVD ${avd} to appear in adb devices`);
  } catch (err) {
    if (bootedSerial) {
      try {
        adb(adbBin, ["-s", bootedSerial, "emu", "kill"]);
      } catch {
        // fall through to SIGTERM
      }
    }
    if (child.exitCode === null) {
      child.kill("SIGTERM");
    }
    throw err;
  }
}

function findServerBinary() {
  const candidates = [
    process.env.SCID_WEB_BIN,
    path.join(REPO_ROOT, "build-web", "scid-web"),
    path.join(REPO_ROOT, "build", "scid-web"),
  ].filter(Boolean);
  for (const bin of candidates) {
    if (fs.existsSync(bin)) return bin;
  }
  throw new Error(
    "scid-web binary not found. Build it first with CMake (e.g. build-web/scid-web) or set SCID_WEB_BIN.",
  );
}

async function startWebServer(port, dbDir) {
  const staticDir = path.join(WEB_ROOT, "dist");
  if (!fs.existsSync(path.join(staticDir, "index.html"))) {
    throw new Error("web/dist/index.html not found. Build frontend first with: npm run build");
  }
  const bin = findServerBinary();
  const tempDbDir = dbDir ? null : fs.mkdtempSync(path.join(os.tmpdir(), "scid-android-test-"));
  const resolvedDbDir = dbDir || tempDbDir;
  const ecoFile = path.join(REPO_ROOT, "scid.eco");

  const args = [
    "--host",
    "127.0.0.1",
    "--port",
    String(port),
    "--db-dir",
    resolvedDbDir,
    "--static-dir",
    staticDir,
    "--read-only",
  ];
  if (fs.existsSync(ecoFile)) {
    args.push("--eco-file", ecoFile);
  }

  let child = null;
  try {
    child = spawn(bin, args, { stdio: "ignore" });

    const healthUrl = `http://127.0.0.1:${port}/api/v1/health`;
    const deadline = Date.now() + 20_000;
    while (Date.now() < deadline) {
      if (child.exitCode !== null) {
        throw new Error(`scid-web exited prematurely with code ${child.exitCode}`);
      }
      try {
        const res = await fetch(healthUrl);
        if (res.ok) {
          return { child, tempDbDir };
        }
      } catch {
        // wait for listen
      }
      await sleep(200);
    }
    throw new Error(`Timed out waiting for scid-web on ${healthUrl}`);
  } catch (err) {
    if (child && child.exitCode === null) {
      child.kill("SIGTERM");
    }
    if (tempDbDir) {
      fs.rmSync(tempDbDir, { recursive: true, force: true });
    }
    throw err;
  }
}

class CdpClient {
  constructor(wsUrl) {
    this.wsUrl = wsUrl;
    this.nextId = 1;
    this.pending = new Map();
    this.eventListeners = new Map();
    this.ws = null;
  }

  #rejectAll(err) {
    for (const entry of this.pending.values()) {
      clearTimeout(entry.timer);
      entry.reject(err);
    }
    this.pending.clear();
    for (const listeners of this.eventListeners.values()) {
      for (const entry of listeners) {
        clearTimeout(entry.timer);
        entry.reject(err);
      }
    }
    this.eventListeners.clear();
  }

  async connect() {
    await new Promise((resolve, reject) => {
      let opened = false;
      const ws = new WebSocket(this.wsUrl);
      this.ws = ws;
      ws.addEventListener("open", () => {
        opened = true;
        resolve();
      });
      ws.addEventListener("error", (ev) => {
        const err = new Error(ev?.message || "CDP WebSocket error");
        if (!opened) reject(err);
        this.#rejectAll(err);
      });
      ws.addEventListener("close", () => {
        const err = new Error("CDP WebSocket closed");
        if (!opened) reject(err);
        this.#rejectAll(err);
      });
      ws.addEventListener("message", (ev) => {
        const msg = JSON.parse(String(ev.data));
        if (msg.id && this.pending.has(msg.id)) {
          const entry = this.pending.get(msg.id);
          this.pending.delete(msg.id);
          clearTimeout(entry.timer);
          if (msg.error) entry.reject(new Error(`CDP error: ${JSON.stringify(msg.error)}`));
          else entry.resolve(msg.result);
        } else if (msg.method && this.eventListeners.has(msg.method)) {
          const listeners = this.eventListeners.get(msg.method);
          this.eventListeners.delete(msg.method);
          for (const entry of listeners) {
            clearTimeout(entry.timer);
            entry.resolve(msg.params);
          }
        }
      });
    });
  }

  waitForEvent(method, timeoutMs = 15_000) {
    if (!this.ws || this.ws.readyState !== WebSocket.OPEN) {
      return Promise.reject(new Error("CDP WebSocket is not open"));
    }
    return new Promise((resolve, reject) => {
      const entry = { resolve, reject, timer: null };
      entry.timer = setTimeout(() => {
        const list = this.eventListeners.get(method);
        if (list) {
          const idx = list.indexOf(entry);
          if (idx >= 0) list.splice(idx, 1);
          if (list.length === 0) this.eventListeners.delete(method);
        }
        reject(new Error(`Timed out waiting for CDP event: ${method}`));
      }, timeoutMs);
      const list = this.eventListeners.get(method) || [];
      list.push(entry);
      this.eventListeners.set(method, list);
    });
  }

  send(method, params = {}, timeoutMs = 15_000) {
    if (!this.ws || this.ws.readyState !== WebSocket.OPEN) {
      return Promise.reject(new Error("CDP WebSocket is not open"));
    }
    const id = this.nextId++;
    return new Promise((resolve, reject) => {
      const timer = setTimeout(() => {
        if (this.pending.delete(id)) {
          reject(new Error(`Timed out waiting for CDP response: ${method}`));
        }
      }, timeoutMs);
      this.pending.set(id, { resolve, reject, timer });
      try {
        this.ws.send(JSON.stringify({ id, method, params }));
      } catch (err) {
        clearTimeout(timer);
        this.pending.delete(id);
        reject(err);
      }
    });
  }

  async eval(expression) {
    const res = await this.send("Runtime.evaluate", {
      expression,
      returnByValue: true,
      awaitPromise: true,
    });
    if (res.exceptionDetails) {
      throw new Error(
        `Page exception: ${res.exceptionDetails.exception?.description || res.exceptionDetails.text}`,
      );
    }
    return res.result?.value;
  }

  close() {
    this.#rejectAll(new Error("CDP client closed"));
    try {
      this.ws?.close();
    } catch {
      // ignore
    }
  }
}

async function waitForCondition(fn, description, timeoutMs = 15_000, pollMs = 200) {
  const deadline = Date.now() + timeoutMs;
  let lastErr = null;
  while (Date.now() < deadline) {
    try {
      const val = await fn();
      if (val) return val;
    } catch (err) {
      lastErr = err;
    }
    await sleep(pollMs);
  }
  throw new Error(
    `Timed out waiting for: ${description}${lastErr ? ` (${lastErr.message})` : ""}`,
  );
}

async function connectChromeTab(adbBin, serial, cdpPort, targetUrl) {
  adb(adbBin, [
    "-s",
    serial,
    "shell",
    "am",
    "start",
    "-a",
    "android.intent.action.VIEW",
    "-d",
    targetUrl,
    "com.android.chrome",
  ]);
  await sleep(1500);
  adb(adbBin, ["-s", serial, "forward", `tcp:${cdpPort}`, "localabstract:chrome_devtools_remote"]);

  const target = await waitForCondition(async () => {
    const res = await fetch(`http://127.0.0.1:${cdpPort}/json/list`);
    if (!res.ok) return null;
    const pages = await res.json();
    return (
      pages.find((p) => p.type === "page" && p.url?.startsWith(targetUrl)) ||
      pages.find((p) => p.type === "page" && p.webSocketDebuggerUrl)
    );
  }, "Android Chrome DevTools page target");

  const cdp = new CdpClient(target.webSocketDebuggerUrl);
  await cdp.connect();
  await cdp.send("Page.enable");
  await cdp.send("Runtime.enable");
  if (!target.url?.startsWith(targetUrl)) {
    await cdp.send("Page.navigate", { url: targetUrl });
  }
  return cdp;
}

function captureScreenshot(adbBin, serial, dir, name) {
  if (!dir) return;
  fs.mkdirSync(dir, { recursive: true });
  const png = execFileSync(adbBin, ["-s", serial, "exec-out", "screencap", "-p"]);
  fs.writeFileSync(path.join(dir, `${name}.png`), png);
}

function snapshotDisplay(adbBin, serial) {
  const sizeOut = adb(adbBin, ["-s", serial, "shell", "wm", "size"]);
  const sizeMatch = sizeOut.match(/Override size:\s*(\S+)/);
  const densityOut = adb(adbBin, ["-s", serial, "shell", "wm", "density"]);
  const densityMatch = densityOut.match(/Override density:\s*(\d+)/);
  const readSetting = (key) => {
    const val = adb(adbBin, ["-s", serial, "shell", "settings", "get", "system", key]);
    return !val || val === "null" ? null : val;
  };
  return {
    size: sizeMatch ? sizeMatch[1] : null,
    density: densityMatch ? densityMatch[1] : null,
    accelRotation: readSetting("accelerometer_rotation"),
    userRotation: readSetting("user_rotation"),
  };
}

function restoreDisplay(adbBin, serial, snap) {
  if (snap.size) adb(adbBin, ["-s", serial, "shell", "wm", "size", snap.size]);
  else adb(adbBin, ["-s", serial, "shell", "wm", "size", "reset"]);
  if (snap.density) adb(adbBin, ["-s", serial, "shell", "wm", "density", String(snap.density)]);
  else adb(adbBin, ["-s", serial, "shell", "wm", "density", "reset"]);
  if (snap.userRotation !== null) {
    adb(adbBin, ["-s", serial, "shell", "settings", "put", "system", "user_rotation", snap.userRotation]);
  } else {
    adb(adbBin, ["-s", serial, "shell", "settings", "delete", "system", "user_rotation"]);
  }
  if (snap.accelRotation !== null) {
    adb(adbBin, ["-s", serial, "shell", "settings", "put", "system", "accelerometer_rotation", snap.accelRotation]);
  } else {
    adb(adbBin, ["-s", serial, "shell", "settings", "delete", "system", "accelerometer_rotation"]);
  }
}

function setDisplay(adbBin, serial, { size, density, rotation }) {
  if (size) adb(adbBin, ["-s", serial, "shell", "wm", "size", size]);
  else adb(adbBin, ["-s", serial, "shell", "wm", "size", "reset"]);
  if (density) adb(adbBin, ["-s", serial, "shell", "wm", "density", String(density)]);
  else adb(adbBin, ["-s", serial, "shell", "wm", "density", "reset"]);
  adb(adbBin, ["-s", serial, "shell", "settings", "put", "system", "accelerometer_rotation", "0"]);
  adb(adbBin, ["-s", serial, "shell", "settings", "put", "system", "user_rotation", String(rotation)]);
}

async function runTests(opts) {
  const adbBin = findAdb();
  let server = null;
  let emu = null;
  let originalDisplay = null;
  let cdp = null;
  const failures = [];

  const runCase = async (name, fn) => {
    try {
      await fn();
      console.log(`  PASS  ${name}`);
    } catch (err) {
      console.error(`  FAIL  ${name}\n        ${err.message}`);
      failures.push({ name, err });
      if (emu && opts.screenshotsDir) {
        try {
          captureScreenshot(
            adbBin,
            emu.serial,
            opts.screenshotsDir,
            `fail-${name.replace(/[^a-z0-9]+/gi, "-").toLowerCase()}`,
          );
        } catch {
          // ignore screenshot failure
        }
      }
    }
  };

  try {
    if (!opts.url) {
      server = await startWebServer(opts.port, opts.dbDir);
    }
    const targetUrl = opts.url || `http://127.0.0.1:${opts.port}`;
    emu = await ensureEmulator(adbBin, opts);
    const { serial } = emu;

    if (!opts.url) {
      adb(adbBin, ["-s", serial, "reverse", `tcp:${opts.port}`, `tcp:${opts.port}`]);
    }

    originalDisplay = snapshotDisplay(adbBin, serial);
    setDisplay(adbBin, serial, { size: null, density: null, rotation: 0 });
    await sleep(800);

    cdp = await connectChromeTab(adbBin, serial, opts.cdpPort, targetUrl);

    await waitForCondition(
      () => cdp.eval(`document.readyState === "complete" && Boolean(document.querySelector(".topbar"))`),
      "scid-web bootstrap",
    );
    if (!opts.url) {
      await cdp.eval(`localStorage.clear(); sessionStorage.clear(); window.__scidPreReload = true;`);
      await Promise.all([
        cdp.waitForEvent("Page.loadEventFired"),
        cdp.send("Page.reload", { ignoreCache: true }),
      ]);
      await waitForCondition(
        () =>
          cdp.eval(
            `!window.__scidPreReload && document.readyState === "complete" && Boolean(document.querySelector(".topbar"))`,
          ),
        "scid-web TopBar after reload",
      );
    }
    await sleep(400);

    console.log(`[android-test] Running scid-web Android Chrome assertions (${targetUrl})`);

    await runCase("Phone portrait: viewport, Auto (tablet) touch scale, single-pane bottom tab bar", async () => {
      const m = await cdp.eval(`(() => {
        const rect = (el) => {
          const r = el?.getBoundingClientRect();
          return r ? { top: r.top, bottom: r.bottom, left: r.left, right: r.right, width: r.width, height: r.height } : null;
        };
        const tabbar = rect(document.querySelector(".mobile-tabbar"));
        const tabBtns = [...document.querySelectorAll(".mobile-tabbar button")].map((b) => ({
          text: b.textContent?.trim(),
          rect: rect(b),
        }));
        return {
          innerWidth: window.innerWidth,
          innerHeight: window.innerHeight,
          scrollWidth: document.documentElement.scrollWidth,
          coarse: window.matchMedia("(pointer: coarse)").matches,
          uiScale: document.documentElement.dataset.uiScale,
          tabbar,
          tabBtns,
        };
      })()`);

      assert.ok(m.innerWidth > 300 && m.innerWidth < 500, `expected phone width 300..500, got ${m.innerWidth}`);
      assert.equal(m.coarse, true, "expected (pointer: coarse) on Android emulator");
      assert.equal(m.uiScale, "tablet", `expected Auto -> tablet scale, got ${m.uiScale}`);
      assert.ok(m.scrollWidth <= m.innerWidth + 2, `horizontal overflow: ${m.scrollWidth} > ${m.innerWidth}`);
      assert.ok(m.tabbar, "expected .mobile-tabbar in phone portrait single-pane mode");
      assert.ok(m.tabbar.bottom <= m.innerHeight + 2, `bottom tabbar clipped (${m.tabbar.bottom} > ${m.innerHeight})`);
      assert.equal(m.tabBtns.length, 5, `expected 5 mobile tabs, got ${m.tabBtns.length}`);
      for (const b of m.tabBtns) {
        assert.ok(b.rect.height >= 42, `mobile tab "${b.text}" height ${b.rect.height} < 42px`);
      }
      captureScreenshot(adbBin, serial, opts.screenshotsDir, "01-phone-portrait");
    });

    await runCase("Phone portrait: compact menu shows UI Size Auto (tablet) & 5 scale buttons", async () => {
      await cdp.eval(`document.querySelector('button[popovertarget="compact-menu-popover"]')?.click()`);
      const menu = await waitForCondition(
        () =>
          cdp.eval(`(() => {
            const pop = document.querySelector("#compact-menu-popover");
            if (!pop || !pop.matches(":popover-open")) return null;
            const radios = [...pop.querySelectorAll('[role="radio"]')].map((r) => r.textContent?.trim());
            return { text: pop.innerText, radios };
          })()`),
        "compact menu popover open",
      );

      assert.ok(/Auto\s*\(tablet\)/i.test(menu.text), `expected Auto (tablet) status in compact menu, got: ${menu.text}`);
      assert.deepEqual(menu.radios, ["Auto", "Compact", "Normal", "Tablet", "Large"]);
      captureScreenshot(adbBin, serial, opts.screenshotsDir, "02-phone-menu");

      await cdp.eval(`document.querySelector("#compact-menu-popover")?.hidePopover()`);
    });

    await runCase("Tablet portrait (800x1280 CSS): compact Layout button visible & no overflow", async () => {
      setDisplay(adbBin, serial, { size: "1600x2560", density: 320, rotation: 0 });
      const m = await waitForCondition(
        () =>
          cdp.eval(`(() => {
            if (window.innerWidth < 700 || window.innerWidth >= 900) return null;
            const layoutBtn = document.querySelector(".topbar-compact-layout-btn");
            const r = layoutBtn?.getBoundingClientRect();
            return {
              innerWidth: window.innerWidth,
              innerHeight: window.innerHeight,
              scrollWidth: document.documentElement.scrollWidth,
              layoutBtnWidth: r ? r.width : 0,
              hasMobileTabbar: Boolean(document.querySelector(".mobile-tabbar")),
            };
          })()`),
        "tablet portrait 800x1280 layout",
      );

      assert.ok(m.scrollWidth <= m.innerWidth + 2, `horizontal overflow: ${m.scrollWidth} > ${m.innerWidth}`);
      assert.ok(m.layoutBtnWidth > 20, "expected .topbar-compact-layout-btn visible on 800px tablet portrait");
      assert.equal(m.hasMobileTabbar, true, "expected single-pane mobile tabbar on 800px portrait tablet");
      captureScreenshot(adbBin, serial, opts.screenshotsDir, "03-tablet-portrait");
    });

    await runCase("Tablet landscape (1280x800 CSS): Auto defaults to 2-column Board + Tabs", async () => {
      setDisplay(adbBin, serial, { size: "1600x2560", density: 320, rotation: 1 });
      const m = await waitForCondition(
        () =>
          cdp.eval(`(() => {
            const rect = (el) => {
              const r = el?.getBoundingClientRect();
              return r ? { top: r.top, bottom: r.bottom, left: r.left, right: r.right, width: r.width, height: r.height } : null;
            };
            if (window.innerWidth < 1100) return null;
            const board = rect(document.querySelector('[data-dock-pane="board"]'));
            const tabs = rect(document.querySelector(".dock-tabs"));
            const tabBtns = [...document.querySelectorAll(".dock-tab-btn")].map((b) => ({
              text: b.textContent?.trim(),
              rect: rect(b),
            }));
            if (!board || !tabs || tabBtns.length < 4) return null;
            return {
              innerWidth: window.innerWidth,
              innerHeight: window.innerHeight,
              scrollWidth: document.documentElement.scrollWidth,
              uiScale: document.documentElement.dataset.uiScale,
              board,
              tabs,
              tabBtns,
            };
          })()`),
        "tablet landscape 2-column Board + Tabs dock layout",
      );

      assert.equal(m.uiScale, "tablet", `expected tablet UI scale, got ${m.uiScale}`);
      assert.ok(m.board.right <= m.tabs.left + 20, `expected Board left of Tabs (board.right=${m.board.right}, tabs.left=${m.tabs.left})`);
      assert.ok(m.scrollWidth <= m.innerWidth + 2, `horizontal overflow: ${m.scrollWidth} > ${m.innerWidth}`);
      const firstTop = m.tabBtns[0].rect.top;
      for (const b of m.tabBtns) {
        assert.ok(Math.abs(b.rect.top - firstTop) <= 2, `dock tab "${b.text}" wrapped to a second row`);
        assert.ok(b.rect.height >= 40, `dock tab "${b.text}" height ${b.rect.height} < 40px`);
      }
      captureScreenshot(adbBin, serial, opts.screenshotsDir, "04-tablet-landscape");
    });

    await runCase("Tablet landscape: Workbench Layout popover & UI Scale override (Large -> Normal -> Auto)", async () => {
      await cdp.eval(`document.querySelector('button[popovertarget="layout-popover"]')?.click()`);
      await waitForCondition(
        () => cdp.eval(`Boolean(document.querySelector("#layout-popover")?.matches(":popover-open"))`),
        "layout popover open",
      );
      captureScreenshot(adbBin, serial, opts.screenshotsDir, "05-tablet-layout-popover");

      for (const [label, expected] of [
        ["Large", "large"],
        ["Normal", "normal"],
        ["Auto", "tablet"],
      ]) {
        await cdp.eval(`(() => {
          const btn = [...document.querySelectorAll('#layout-popover [role="radio"]')].find(
            (b) => b.textContent?.trim() === ${JSON.stringify(label)}
          );
          btn?.click();
        })()`);
        const scale = await waitForCondition(
          () =>
            cdp.eval(
              `document.documentElement.dataset.uiScale === ${JSON.stringify(expected)} ? document.documentElement.dataset.uiScale : null`,
            ),
          `data-ui-scale=${expected}`,
        );
        assert.equal(scale, expected);
      }

      await cdp.eval(`document.querySelector("#layout-popover")?.hidePopover()`);

      // Switch right-pane tabs cleanly (Games -> Engine -> Notation)
      for (const tabLabel of ["Games", "Engine", "Notation"]) {
        await cdp.eval(`(() => {
          const btn = [...document.querySelectorAll(".dock-tab-btn")].find(
            (b) => b.textContent?.trim() === ${JSON.stringify(tabLabel)}
          );
          btn?.click();
        })()`);
        const selected = await waitForCondition(
          () =>
            cdp.eval(
              `document.querySelector('.dock-tab-btn[aria-selected="true"]')?.textContent?.trim() === ${JSON.stringify(tabLabel)}`,
            ),
          `dock tab "${tabLabel}" selected`,
        );
        assert.equal(selected, true);
      }
    });
  } finally {
    cdp?.close();
    if (emu) {
      if (originalDisplay) {
        try {
          restoreDisplay(adbBin, emu.serial, originalDisplay);
        } catch {
          // ignore
        }
      }
      try {
        adb(adbBin, ["-s", emu.serial, "forward", "--remove", `tcp:${opts.cdpPort}`]);
      } catch {
        // ignore
      }
      if (!opts.url) {
        try {
          adb(adbBin, ["-s", emu.serial, "reverse", "--remove", `tcp:${opts.port}`]);
        } catch {
          // ignore
        }
      }
      if (emu.child) {
        try {
          adb(adbBin, ["-s", emu.serial, "emu", "kill"]);
        } catch {
          emu.child.kill("SIGTERM");
        }
      }
    }
    if (server) {
      server.child.kill("SIGTERM");
      if (server.tempDbDir) {
        fs.rmSync(server.tempDbDir, { recursive: true, force: true });
      }
    }
  }

  if (failures.length > 0) {
    console.error(`\n[android-test] ${failures.length} test(s) failed.`);
    process.exit(1);
  }
  console.log("\n[android-test] All scid-web Android emulator assertions passed!");
}

runTests(parseArgs(process.argv.slice(2))).catch((err) => {
  console.error("[android-test] Fatal:", err.message || err);
  process.exit(1);
});
