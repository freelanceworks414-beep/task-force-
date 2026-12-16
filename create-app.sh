#!/bin/bash
# Creates the Task Force Android app's code. GitHub runs this for you.
set -e
mkdir -p app app/src/main app/src/main/assets app/src/main/java/com/army/taskforce app/src/main/res/drawable
cat > app/build.gradle << 'EOF_FILE'
plugins { id 'com.android.application' }
android {
    namespace 'com.army.taskforce'
    compileSdk 34
    defaultConfig {
        applicationId 'com.army.taskforce'
        minSdk 24
        targetSdk 34
        versionCode 1
        versionName '1.0'
    }
    signingConfigs {
        debug {
            storeFile file('team.keystore')
            storePassword 'android'
            keyAlias 'androiddebugkey'
            keyPassword 'android'
        }
    }
    buildTypes {
        debug { signingConfig signingConfigs.debug }
    }
    compileOptions {
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }
}
EOF_FILE
cat > app/src/main/AndroidManifest.xml << 'EOF_FILE'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" android:maxSdkVersion="32" />
    <uses-permission android:name="android.permission.USE_EXACT_ALARM" />
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
    <uses-permission android:name="android.permission.VIBRATE" />
    <application
        android:label="Task Force"
        android:icon="@drawable/ic_launcher"
        android:allowBackup="false"
        android:theme="@android:style/Theme.Material.NoActionBar">
        <activity android:name=".MainActivity" android:exported="true"
            android:configChanges="orientation|screenSize|keyboardHidden"
            android:windowSoftInputMode="adjustResize">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
        <receiver android:name=".AlarmReceiver" android:exported="false" />
        <receiver android:name=".BootReceiver" android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED" />
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED" />
            </intent-filter>
        </receiver>
    </application>
</manifest>
EOF_FILE
cat > app/src/main/assets/index.html << 'EOF_FILE'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, viewport-fit=cover">
<title>Task Force</title>
<style>
  :root {
    --bg: #161b0f;
    --panel: #232b18;
    --panel2: #2c3620;
    --line: #445231;
    --olive: #4b5320;
    --olive2: #5f6b2c;
    --khaki: #c8b273;
    --sand: #e6dfc4;
    --muted: #9da688;
    --red: #b8462e;
    --amber: #d39a2c;
    --green: #7a9a34;
    --blue: #6f8a96;
    --stencil: "sans-serif-condensed", "Roboto Condensed", "Arial Narrow", "Oswald", Impact, sans-serif;
  }
  * { box-sizing: border-box; margin: 0; padding: 0; -webkit-tap-highlight-color: transparent; }
  html, body { background: var(--bg); color: var(--sand); }
  body { font-family: system-ui, -apple-system, Roboto, "Segoe UI", sans-serif; font-size: 15px; min-height: 100vh; }
  button, input, select, textarea { font: inherit; color: inherit; }
  .camo {
    background-color: #33401f;
    background-image:
      radial-gradient(ellipse 34% 26% at 22% 30%, #46572a 0 98%, transparent 100%),
      radial-gradient(ellipse 30% 22% at 72% 62%, #1f2914 0 98%, transparent 100%),
      radial-gradient(ellipse 26% 30% at 44% 82%, #5a6a34 0 98%, transparent 100%),
      radial-gradient(ellipse 22% 18% at 88% 18%, #262f18 0 98%, transparent 100%),
      radial-gradient(ellipse 18% 14% at 8% 78%, #6b6a3e 0 98%, transparent 100%);
    background-size: 150px 110px, 170px 130px, 130px 150px, 190px 140px, 120px 120px;
  }
  .stencil { font-family: var(--stencil); font-weight: 700; text-transform: uppercase; letter-spacing: .12em; }
  .hidden { display: none !important; }

  /* ---------- auth screens ---------- */
  .auth { min-height: 100vh; display: flex; flex-direction: column; justify-content: center; padding: 28px 18px; }
  .crest { text-align: center; margin-bottom: 22px; }
  .crest .star { width: 74px; height: 74px; margin: 0 auto 10px; border-radius: 50%; background: var(--bg);
    border: 3px solid var(--khaki); display: grid; place-items: center; font-size: 38px; color: var(--khaki); box-shadow: 0 6px 20px rgba(0,0,0,.5); }
  .crest h1 { font-size: 30px; color: var(--sand); text-shadow: 0 2px 0 #000; }
  .crest p { color: var(--khaki); font-size: 12px; margin-top: 4px; letter-spacing: .3em; }
  .auth .box { background: rgba(22,27,15,.94); border: 1px solid var(--line); border-radius: 6px; padding: 18px; box-shadow: 0 10px 30px rgba(0,0,0,.5); }
  .auth .box h2 { font-size: 15px; color: var(--khaki); margin-bottom: 12px; }

  /* ---------- forms ---------- */
  label.f { display: block; font-size: 11px; color: var(--muted); margin: 12px 0 5px; letter-spacing: .14em; text-transform: uppercase; font-family: var(--stencil); font-weight: 700; }
  input.i, select.i, textarea.i { width: 100%; background: #10140a; border: 1px solid var(--line); border-radius: 4px; padding: 12px; font-size: 16px; color: var(--sand); outline: none; }
  textarea.i { min-height: 80px; resize: vertical; }
  input.i:focus, select.i:focus, textarea.i:focus { border-color: var(--khaki); }
  input[type=datetime-local].i { color-scheme: dark; }
  .btn { display: inline-flex; align-items: center; justify-content: center; gap: 6px; border: 0; border-radius: 4px; padding: 12px 16px;
    background: var(--olive); color: var(--sand); font-family: var(--stencil); font-weight: 700; text-transform: uppercase; letter-spacing: .1em;
    font-size: 14px; cursor: pointer; border-bottom: 3px solid #2f3514; }
  .btn:active { transform: translateY(1px); border-bottom-width: 2px; }
  .btn.full { width: 100%; margin-top: 16px; padding: 14px; font-size: 15px; }
  .btn.khaki { background: var(--khaki); color: #1e2410; border-bottom-color: #8d7b45; }
  .btn.ghost { background: transparent; border: 1px solid var(--line); color: var(--khaki); }
  .btn.red { background: var(--red); border-bottom-color: #74281a; }
  .btn.sm { padding: 8px 11px; font-size: 12px; }
  .btn[disabled] { opacity: .5; }
  .err { color: #f0a08c; font-size: 13px; margin-top: 10px; min-height: 1em; }
  .note { color: var(--muted); font-size: 13px; margin-top: 12px; line-height: 1.45; }

  /* ---------- app shell ---------- */
  header.top { position: sticky; top: 0; z-index: 5; padding: 14px 16px 12px; border-bottom: 3px solid var(--khaki); box-shadow: 0 4px 14px rgba(0,0,0,.45); }
  header.top .unit { font-size: 19px; color: var(--sand); text-shadow: 0 2px 0 #000; }
  header.top .who { font-size: 12px; color: #f1e8c6; margin-top: 3px; text-shadow: 0 1px 0 #000; }
  header.top .who b { color: var(--khaki); }
  .offline { background: var(--amber); color: #1e1606; font-size: 12px; font-weight: 700; text-align: center; padding: 6px; }
  main { padding: 14px 14px 100px; }
  nav.tabs { position: fixed; left: 0; right: 0; bottom: 0; z-index: 6; display: flex; background: #10140a; border-top: 2px solid var(--olive); padding-bottom: env(safe-area-inset-bottom); }
  nav.tabs button { flex: 1; background: none; border: 0; padding: 9px 2px 10px; color: var(--muted); font-size: 10px; font-family: var(--stencil); font-weight: 700; letter-spacing: .08em; text-transform: uppercase; }
  nav.tabs button .ic { display: block; font-size: 20px; margin-bottom: 2px; filter: grayscale(1) brightness(1.3); }
  nav.tabs button.on { color: var(--khaki); background: #1c2312; box-shadow: inset 0 3px 0 var(--khaki); }
  nav.tabs button.on .ic { filter: none; }

  .sec-title { display: flex; align-items: center; justify-content: space-between; margin: 6px 2px 12px; }
  .sec-title h2 { font-size: 16px; color: var(--khaki); }
  .sec-title h2::before { content: "\2605 "; color: var(--olive2); }
  .chips { display: flex; gap: 8px; overflow-x: auto; padding-bottom: 6px; margin-bottom: 8px; }
  .chip { white-space: nowrap; border: 1px solid var(--line); background: var(--panel); color: var(--muted); border-radius: 30px; padding: 6px 12px; font-size: 13px; }
  .chip.on { background: var(--khaki); color: #1e2410; border-color: var(--khaki); font-weight: 700; }

  .card { background: var(--panel); border: 1px solid var(--line); border-left: 5px solid var(--olive2); border-radius: 5px; padding: 13px; margin-bottom: 10px; position: relative; }
  .card.done { border-left-color: var(--green); }
  .card.progress { border-left-color: var(--blue); }
  .card.overdue { border-left-color: var(--red); }
  .card.soon { border-left-color: var(--amber); }
  .card h3 { font-size: 16px; font-weight: 700; color: var(--sand); padding-right: 74px; word-wrap: break-word; }
  .card .det { color: #cfc9ad; font-size: 14px; margin-top: 6px; white-space: pre-wrap; word-wrap: break-word; }
  .card .meta { color: var(--muted); font-size: 12.5px; margin-top: 8px; line-height: 1.6; }
  .card .meta b { color: var(--sand); font-weight: 600; }
  .card .acts { display: flex; gap: 8px; margin-top: 11px; flex-wrap: wrap; }
  .badge { position: absolute; top: 12px; right: 12px; font-family: var(--stencil); font-weight: 700; letter-spacing: .08em; font-size: 10.5px; padding: 4px 7px; border-radius: 3px; text-transform: uppercase; }
  .b-pending { background: #3d4429; color: var(--khaki); }
  .b-progress { background: var(--blue); color: #0e1517; }
  .b-done { background: var(--green); color: #10160a; }
  .b-overdue { background: var(--red); color: #fff; }
  .b-late { background: #8a5a22; color: #fff; }
  .new { display: inline-block; background: var(--amber); color: #1e1606; font-size: 10px; font-weight: 800; padding: 2px 6px; border-radius: 3px; margin-right: 6px; vertical-align: 2px; letter-spacing: .1em; }
  .empty { text-align: center; color: var(--muted); padding: 34px 10px; border: 1px dashed var(--line); border-radius: 6px; }
  .empty .big { font-size: 34px; margin-bottom: 8px; }

  .fab { position: fixed; right: 16px; bottom: 78px; z-index: 7; width: 58px; height: 58px; border-radius: 50%; border: 3px solid var(--bg);
    background: var(--khaki); color: #1e2410; font-size: 30px; font-weight: 700; box-shadow: 0 6px 18px rgba(0,0,0,.55); }

  /* report */
  .stats { display: grid; grid-template-columns: repeat(2, 1fr); gap: 8px; margin-bottom: 14px; }
  .stat { background: var(--panel); border: 1px solid var(--line); border-radius: 5px; padding: 12px; }
  .stat .n { font-size: 26px; font-family: var(--stencil); font-weight: 700; color: var(--sand); }
  .stat .l { font-size: 11px; color: var(--muted); letter-spacing: .12em; text-transform: uppercase; margin-top: 2px; }
  .stat.g .n { color: #a9c75c; } .stat.r .n { color: #ef8b73; } .stat.a .n { color: #e9bb5c; }
  .bar { height: 9px; background: #12160b; border-radius: 6px; overflow: hidden; margin: 10px 0 8px; display: flex; }
  .bar i { display: block; height: 100%; }
  .legend { display: flex; flex-wrap: wrap; gap: 6px 12px; font-size: 12.5px; color: var(--muted); }
  .legend span::before { content: ""; display: inline-block; width: 9px; height: 9px; border-radius: 2px; margin-right: 5px; background: var(--c); }
  .rlist { margin-top: 10px; border-top: 1px dashed var(--line); padding-top: 8px; }
  .rrow { display: flex; justify-content: space-between; gap: 8px; padding: 7px 0; border-bottom: 1px solid #2a3320; font-size: 13px; }
  .rrow .t { color: var(--sand); flex: 1; min-width: 0; word-wrap: break-word; }
  .rrow .s { text-align: right; color: var(--muted); font-size: 12px; white-space: nowrap; }
  .toggle { background: none; border: 0; color: var(--khaki); font-size: 13px; margin-top: 8px; text-decoration: underline; }

  /* team */
  .soldier { display: flex; gap: 12px; align-items: center; }
  .avatar { width: 46px; height: 46px; min-width: 46px; border-radius: 6px; display: grid; place-items: center; font-family: var(--stencil); font-weight: 700;
    font-size: 18px; color: var(--sand); border: 2px solid var(--khaki); }
  .soldier .nm { font-weight: 700; font-size: 16px; }
  .soldier .un { color: var(--muted); font-size: 13px; }

  /* personal log */
  .lock { background: #1d2414; border: 1px solid var(--line); border-radius: 5px; padding: 10px 12px; font-size: 13px; color: var(--khaki); margin-bottom: 12px; }
  .ptask { display: flex; gap: 12px; align-items: center; background: var(--panel); border: 1px solid var(--line); border-radius: 5px; padding: 11px; margin-bottom: 8px; }
  .ptask .ck { width: 28px; height: 28px; min-width: 28px; border-radius: 4px; border: 2px solid var(--khaki); background: transparent; color: #10160a; font-weight: 900; }
  .ptask.done .ck { background: var(--green); border-color: var(--green); }
  .ptask.done .pt { text-decoration: line-through; opacity: .55; }
  .ptask .pt { flex: 1; min-width: 0; word-wrap: break-word; }
  .ptask .pm { font-size: 12px; color: var(--muted); margin-top: 2px; }
  .ptask .x { background: none; border: 0; color: #e07a62; font-size: 19px; padding: 4px 6px; }

  /* profile dog tag */
  .tag { margin: 4px auto 18px; max-width: 330px; background: linear-gradient(145deg, #b9b9b0, #8e8f86 60%, #a7a89f); color: #1a1a16; border-radius: 26px 26px 26px 26px / 40px 40px 40px 40px;
    padding: 22px 26px 20px 60px; position: relative; box-shadow: 0 8px 22px rgba(0,0,0,.6), inset 0 1px 0 rgba(255,255,255,.5); font-family: "Courier New", monospace; font-weight: 700; }
  .tag::before { content: ""; position: absolute; left: 20px; top: 50%; width: 18px; height: 18px; margin-top: -9px; border-radius: 50%; background: var(--bg); box-shadow: inset 0 2px 3px rgba(0,0,0,.6); }
  .tag div { font-size: 14px; letter-spacing: .06em; line-height: 1.55; text-transform: uppercase; word-break: break-all; }
  .tag .big { font-size: 17px; }

  /* modal */
  .modal { position: fixed; inset: 0; z-index: 20; background: rgba(0,0,0,.65); display: flex; align-items: flex-end; justify-content: center; }
  .sheet { width: 100%; max-width: 560px; max-height: 92vh; overflow-y: auto; background: var(--bg); border-top: 4px solid var(--khaki); border-radius: 10px 10px 0 0; padding: 18px 16px 26px; }
  .sheet h2 { color: var(--khaki); font-size: 17px; margin-bottom: 4px; }
  .row2 { display: flex; gap: 10px; } .row2 > * { flex: 1; }
  .creds { background: #10140a; border: 2px dashed var(--khaki); border-radius: 6px; padding: 14px; margin-top: 12px; font-family: "Courier New", monospace; font-size: 16px; line-height: 1.8; }
  .creds b { color: var(--khaki); }

  #toast { position: fixed; left: 50%; bottom: 92px; transform: translateX(-50%); z-index: 30; background: var(--khaki); color: #1e2410; font-weight: 700;
    padding: 11px 16px; border-radius: 4px; box-shadow: 0 6px 18px rgba(0,0,0,.5); font-size: 14px; max-width: 90vw; text-align: center; opacity: 0; pointer-events: none; transition: opacity .2s; }
  #toast.show { opacity: 1; }
  .spin { display: inline-block; width: 16px; height: 16px; border: 2px solid currentColor; border-right-color: transparent; border-radius: 50%; animation: sp .7s linear infinite; }
  @keyframes sp { to { transform: rotate(360deg); } }
  .center-load { min-height: 100vh; display: grid; place-items: center; color: var(--khaki); }
</style>
</head>
<body>
<div id="app"><div class="center-load camo"><div class="crest"><div class="star">&#9733;</div><h1 class="stencil">Task Force</h1><p class="stencil">Loading&hellip;</p></div></div></div>
<div id="modal" class="modal hidden"><div class="sheet" id="sheet"></div></div>
<div id="toast"></div>

<script src="config.js"></script>
<script>
(function () {
  'use strict';
  var CFG = window.CONFIG || {};
  var KEY = (CFG.API_KEY || '').trim();
  var DB = (CFG.DATABASE_URL || '').trim().replace(/\/+$/, '');
  var DOMAIN = '@taskforce-team.app';
  var REMIND_MIN = 5;

  // ======================= storage (on the phone) =======================
  var store = {
    get: function (k) { try { return window.Android ? Android.getItem(k) : localStorage.getItem(k); } catch (e) { return null; } },
    set: function (k, v) { try { window.Android ? Android.setItem(k, v) : localStorage.setItem(k, v); } catch (e) {} },
    del: function (k) { try { window.Android ? Android.removeItem(k) : localStorage.removeItem(k); } catch (e) {} }
  };

  // ======================= network =======================
  var reqSeq = 0, waiting = {};
  window.__httpDone = function (id, code, text) { var cb = waiting[id]; delete waiting[id]; if (cb) cb({ code: code, text: text }); };

  function http(method, url, body, ctype) {
    ctype = ctype || 'application/json';
    if (window.Android && Android.http) {
      return new Promise(function (res) { var id = ++reqSeq; waiting[id] = res; Android.http(id, method, url, body == null ? null : body, ctype); });
    }
    var opt = { method: method, headers: {} };
    if (body != null) { opt.body = body; opt.headers['Content-Type'] = ctype; }
    return fetch(url, opt).then(function (r) { return r.text().then(function (t) { return { code: r.status, text: t }; }); })
      .catch(function (e) { return { code: 0, text: String(e) }; });
  }

  function NetErr(msg) { var e = new Error(msg); e.offline = true; return e; }

  function friendly(m) {
    m = String(m || '');
    if (/INVALID_LOGIN_CREDENTIALS|EMAIL_NOT_FOUND|INVALID_PASSWORD|INVALID_EMAIL/.test(m)) return 'Wrong username or password.';
    if (/EMAIL_EXISTS/.test(m)) return 'That username is already taken. Choose another.';
    if (/WEAK_PASSWORD/.test(m)) return 'Password must be at least 6 characters.';
    if (/TOO_MANY_ATTEMPTS/.test(m)) return 'Too many tries. Wait a few minutes and try again.';
    if (/USER_DISABLED/.test(m)) return 'This account has been disabled.';
    if (/Permission denied/i.test(m)) return 'Access denied.';
    if (/API key not valid|API_KEY_INVALID/i.test(m)) return 'App setup error: the Firebase API key is wrong.';
    if (/TOKEN_EXPIRED|INVALID_REFRESH_TOKEN|USER_NOT_FOUND/.test(m)) return 'Session expired. Please log in again.';
    if (/OPERATION_NOT_ALLOWED|PASSWORD_LOGIN_DISABLED/.test(m)) return 'App setup error: turn on Email/Password sign-in in Firebase.';
    return m;
  }

  function call(method, url, bodyStr, ctype) {
    return http(method, url, bodyStr, ctype).then(function (r) {
      var data = null;
      try { data = r.text ? JSON.parse(r.text) : null; } catch (e) { data = r.text; }
      if (r.code === 0) throw NetErr('No internet connection.');
      if (r.code >= 400) {
        var msg = data && data.error ? (data.error.message || data.error) : ('Error ' + r.code);
        var e = new Error(friendly(msg)); e.code = r.code; e.raw = msg; throw e;
      }
      return data;
    });
  }

  function authCall(endpoint, obj) {
    return call('POST', 'https://identitytoolkit.googleapis.com/v1/accounts:' + endpoint + '?key=' + encodeURIComponent(KEY), JSON.stringify(obj));
  }
  var emailOf = function (u) { return u.toLowerCase() + DOMAIN; };

  // ======================= session =======================
  var sess = null; // {uid, idToken, refreshToken, exp}
  function saveSess() { if (sess) store.set('session', JSON.stringify(sess)); else store.del('session'); }

  function token() {
    if (!sess) return Promise.reject(new Error('Not logged in'));
    if (Date.now() < sess.exp - 60000) return Promise.resolve(sess.idToken);
    return call('POST', 'https://securetoken.googleapis.com/v1/token?key=' + encodeURIComponent(KEY),
      'grant_type=refresh_token&refresh_token=' + encodeURIComponent(sess.refreshToken), 'application/x-www-form-urlencoded')
      .then(function (r) {
        sess.idToken = r.id_token; sess.refreshToken = r.refresh_token;
        sess.exp = Date.now() + (+r.expires_in || 3600) * 1000; saveSess();
        return sess.idToken;
      });
  }

  function db(method, path, value) {
    return token().then(function (t) {
      return call(method, DB + '/' + path + '.json?auth=' + encodeURIComponent(t), value === undefined ? null : JSON.stringify(value));
    });
  }
  function dbPublic(path) { return call('GET', DB + '/' + path + '.json', null); }

  // ======================= helpers =======================
  function esc(s) { return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; }); }
  function $(id) { return document.getElementById(id); }
  function newId() { return Date.now().toString(36) + Math.random().toString(36).slice(2, 7); }
  function pad(n) { return (n < 10 ? '0' : '') + n; }
  function toInput(ms) { var d = new Date(ms); return d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate()) + 'T' + pad(d.getHours()) + ':' + pad(d.getMinutes()); }
  function fromInput(v) { if (!v) return null; var t = new Date(v).getTime(); return isNaN(t) ? null : t; }
  function fmt(ms) {
    if (!ms) return '-';
    var d = new Date(ms), now = new Date();
    var time = d.toLocaleTimeString('en-IN', { hour: 'numeric', minute: '2-digit' });
    var day0 = new Date(now.getFullYear(), now.getMonth(), now.getDate()).getTime();
    if (ms >= day0 && ms < day0 + 864e5) return 'Today ' + time;
    if (ms >= day0 + 864e5 && ms < day0 + 2 * 864e5) return 'Tomorrow ' + time;
    if (ms >= day0 - 864e5 && ms < day0) return 'Yesterday ' + time;
    return d.toLocaleDateString('en-IN', { day: 'numeric', month: 'short' }) + ', ' + time;
  }
  function dur(ms) {
    ms = Math.abs(ms); var m = Math.round(ms / 60000);
    if (m < 60) return m + 'm';
    var h = Math.floor(m / 60); if (h < 24) return h + 'h ' + (m % 60) + 'm';
    var d = Math.floor(h / 24); return d + 'd ' + (h % 24) + 'h';
  }
  function initials(n) { return String(n || '?').trim().split(/\s+/).slice(0, 2).map(function (w) { return w[0]; }).join('').toUpperCase(); }
  function hash(s) { var h = 7; for (var i = 0; i < s.length; i++) h = (h * 31 + s.charCodeAt(i)) | 0; return Math.abs(h) % 2000000000 + 1; }
  var toastT;
  function toast(m) { var t = $('toast'); t.textContent = m; t.classList.add('show'); clearTimeout(toastT); toastT = setTimeout(function () { t.classList.remove('show'); }, 2600); }
  function busy(btn, on, label) { if (!btn) return; if (on) { btn.dataset.l = btn.innerHTML; btn.innerHTML = '<span class="spin"></span>'; btn.disabled = true; } else { btn.innerHTML = label || btn.dataset.l; btn.disabled = false; } }
  function validUser(u) { return /^[a-z0-9_.]{3,20}$/.test(u); }

  // mission state
  function stateOf(t, now) {
    now = now || Date.now();
    if (t.status === 'done') return (t.doneAt && t.deadline && t.doneAt > t.deadline) ? 'late' : 'ontime';
    if (t.deadline && now > t.deadline) return 'overdue';
    return t.status === 'progress' ? 'progress' : 'pending';
  }
  var BADGE = { ontime: ['b-done', 'Complete'], late: ['b-late', 'Done late'], overdue: ['b-overdue', 'Overdue'], progress: ['b-progress', 'In progress'], pending: ['b-pending', 'Pending'] };

  // ======================= data =======================
  var D = { config: {}, me: null, users: {}, tasks: {}, personal: {} };
  var offline = false;
  var tab = null, filters = { member: 'all', status: 'active', period: 'all' };

  function isHead() { return D.me && D.me.role === 'head'; }
  function cacheKey() { return 'cache_' + (sess && sess.uid); }

  function loadAll() {
    var uid = sess.uid;
    return dbPublic('config').then(function (cfg) {
      D.config = cfg || {};
      return db('GET', 'users/' + uid);
    }).then(function (me) {
      if (!me || me.active !== true) { var e = new Error('Your account is not active. Contact your commander.'); e.inactive = true; throw e; }
      D.me = me;
      if (me.role === 'head') {
        return Promise.all([db('GET', 'users'), db('GET', 'tasks'), db('GET', 'personal/' + uid)]).then(function (r) {
          D.users = r[0] || {}; D.tasks = r[1] || {}; D.personal = r[2] || {};
        });
      }
      return Promise.all([db('GET', 'tasks/' + uid), db('GET', 'personal/' + uid)]).then(function (r) {
        D.users = {}; D.users[uid] = me;
        D.tasks = {}; D.tasks[uid] = r[0] || {}; D.personal = r[1] || {};
      });
    }).then(function () {
      offline = false;
      store.set(cacheKey(), JSON.stringify(D));
      setReminders();
    }).catch(function (e) {
      if (e.offline) {
        var c = store.get(cacheKey());
        if (c) { D = JSON.parse(c); offline = true; setReminders(); return; }
      }
      throw e;
    });
  }

  function members() {
    return Object.keys(D.users).filter(function (k) { return D.users[k].active && D.users[k].role !== 'head'; })
      .map(function (k) { var u = D.users[k]; u.uid = k; return u; })
      .sort(function (a, b) { return String(a.name).localeCompare(String(b.name)); });
  }
  function allMissions() {
    var out = [];
    Object.keys(D.tasks || {}).forEach(function (uid) {
      var g = D.tasks[uid] || {};
      Object.keys(g).forEach(function (tid) { var t = g[tid]; t.id = tid; t.uid = uid; out.push(t); });
    });
    return out;
  }
  function displayName(u) { if (!u) return 'Unknown'; return (u.rank ? u.rank + ' ' : '') + u.name; }

  // ======================= reminders (phone notifications) =======================
  function setReminders() {
    if (!window.Android || !Android.setReminders || !sess) return;
    var now = Date.now(), list = [];
    allMissions().forEach(function (t) {
      if (t.uid !== sess.uid || t.status === 'done' || !t.deadline) return;
      var at = t.deadline - REMIND_MIN * 60000;
      if (at > now) list.push({ id: hash('m' + t.id), title: '★ Mission due in ' + REMIND_MIN + ' min', body: t.title + ' – deadline ' + fmt(t.deadline), at: at });
    });
    Object.keys(D.personal || {}).forEach(function (k) {
      var p = D.personal[k];
      if (p.done || !p.time) return;
      var at = p.time - REMIND_MIN * 60000;
      if (at > now) list.push({ id: hash('p' + k), title: '⏰ In ' + REMIND_MIN + ' min', body: p.title + ' – at ' + fmt(p.time), at: at });
    });
    try { Android.setReminders(JSON.stringify(list)); } catch (e) {}
  }

  // ======================= screens: setup / login =======================
  function shell(inner) { $('app').innerHTML = inner; }

  function crest(sub) {
    return '<div class="crest"><div class="star">&#9733;</div><h1 class="stencil">' + esc((D.config && D.config.teamName) || 'Task Force') +
      '</h1><p class="stencil">' + esc(sub) + '</p></div>';
  }

  function renderConfigMissing() {
    shell('<div class="auth camo">' + crest('Setup needed') + '<div class="box"><h2 class="stencil">Firebase not connected</h2>' +
      '<p class="note">This app was built without its Firebase settings. Fill in <b>firebase-config.txt</b> on GitHub and build the app again.</p></div></div>');
  }

  function renderSetup() {
    shell('<div class="auth camo">' + crest('First-time setup') +
      '<div class="box"><h2 class="stencil">Create commander account</h2>' +
      '<p class="note" style="margin-top:0">Do this once. This account will control the whole team.</p>' +
      '<label class="f">Unit / team name</label><input class="i" id="s_team" placeholder="e.g. Alpha Company" maxlength="40">' +
      '<div class="row2"><div><label class="f">Rank (optional)</label><input class="i" id="s_rank" placeholder="e.g. Capt" maxlength="20"></div>' +
      '<div><label class="f">Your name</label><input class="i" id="s_name" maxlength="40"></div></div>' +
      '<label class="f">Username</label><input class="i" id="s_user" autocapitalize="none" autocomplete="off" placeholder="small letters, numbers" maxlength="20">' +
      '<label class="f">Password</label><input class="i" id="s_pass" type="password" placeholder="at least 6 characters">' +
      '<button class="btn khaki full" id="s_go">&#9733; Create &amp; enter</button><div class="err" id="s_err"></div></div></div>');
    $('s_go').onclick = function () {
      var team = $('s_team').value.trim(), name = $('s_name').value.trim(), rank = $('s_rank').value.trim();
      var user = $('s_user').value.trim().toLowerCase(), pass = $('s_pass').value;
      var err = $('s_err'); err.textContent = '';
      if (!team || !name) return err.textContent = 'Enter the team name and your name.';
      if (!validUser(user)) return err.textContent = 'Username: 3-20 small letters, numbers, _ or .';
      if (pass.length < 6) return err.textContent = 'Password must be at least 6 characters.';
      var b = this; busy(b, true);
      authCall('signUp', { email: emailOf(user), password: pass, returnSecureToken: true }).then(function (r) {
        sess = { uid: r.localId, idToken: r.idToken, refreshToken: r.refreshToken, exp: Date.now() + (+r.expiresIn || 3600) * 1000 };
        saveSess();
        return db('PUT', 'config/headUid', sess.uid);
      }).then(function () { return db('PUT', 'config/teamName', team); })
        .then(function () { return db('PUT', 'users/' + sess.uid, { username: user, name: name, rank: rank, role: 'head', active: true, createdAt: Date.now() }); })
        .then(function () { return loadAll(); })
        .then(function () { tab = 'missions'; renderHome(); toast('Welcome, Commander!'); })
        .catch(function (e) {
          busy(b, false);
          err.textContent = e.code === 401 || /denied/i.test(e.message) ? 'This team already has a commander. Please log in instead.' : e.message;
        });
    };
  }

  function renderLogin(msg) {
    shell('<div class="auth camo">' + crest('Authorised personnel only') +
      '<div class="box"><h2 class="stencil">&#128274; Log in</h2>' +
      '<label class="f">Username</label><input class="i" id="l_user" autocapitalize="none" autocomplete="username" maxlength="20">' +
      '<label class="f">Password</label><input class="i" id="l_pass" type="password" autocomplete="current-password">' +
      '<button class="btn khaki full" id="l_go">Report for duty</button><div class="err" id="l_err">' + esc(msg || '') + '</div>' +
      '<p class="note">Your username and password are given by your commander.</p></div></div>');
    var go = function () {
      var user = $('l_user').value.trim().toLowerCase(), pass = $('l_pass').value, err = $('l_err');
      err.textContent = '';
      if (!user || !pass) return err.textContent = 'Enter your username and password.';
      var b = $('l_go'); busy(b, true);
      authCall('signInWithPassword', { email: emailOf(user), password: pass, returnSecureToken: true }).then(function (r) {
        sess = { uid: r.localId, idToken: r.idToken, refreshToken: r.refreshToken, exp: Date.now() + (+r.expiresIn || 3600) * 1000 };
        saveSess();
        return loadAll();
      }).then(function () { tab = 'missions'; renderHome(); toast('Welcome, ' + D.me.name + '!'); })
        .catch(function (e) {
          busy(b, false);
          if (e.inactive) { sess = null; saveSess(); }
          err.textContent = e.offline ? 'No internet. Connect and try again.' : e.message;
        });
    };
    $('l_go').onclick = go;
    $('l_pass').onkeydown = function (e) { if (e.key === 'Enter') go(); };
  }

  function logout() {
    if (window.Android && Android.setReminders) try { Android.setReminders('[]'); } catch (e) {}
    store.del(cacheKey());
    sess = null; saveSess(); D = { config: D.config, me: null, users: {}, tasks: {}, personal: {} };
    renderLogin();
  }

  // ======================= home shell =======================
  var TABS_HEAD = [['missions', '🎯', 'Missions'], ['team', '🪖', 'Team'], ['report', '📊', 'Report'], ['log', '📓', 'My Log'], ['profile', '🎖️', 'Profile']];
  var TABS_MEMBER = [['missions', '🎯', 'Missions'], ['log', '📓', 'My Log'], ['profile', '🎖️', 'Profile']];

  function renderHome() {
    var tabs = isHead() ? TABS_HEAD : TABS_MEMBER;
    if (!tab || !tabs.some(function (t) { return t[0] === tab; })) tab = 'missions';
    var roleTxt = isHead() ? 'Commander' : 'Soldier';
    var html = '<header class="top camo"><div class="unit stencil">&#9733; ' + esc(D.config.teamName || 'Task Force') + '</div>' +
      '<div class="who">' + roleTxt + ': <b>' + esc(displayName(D.me)) + '</b></div></header>' +
      (offline ? '<div class="offline">&#9888; Offline &ndash; showing saved data. Changes need internet.</div>' : '') +
      '<main id="main"></main><nav class="tabs">' +
      tabs.map(function (t) { return '<button data-tab="' + t[0] + '" class="' + (t[0] === tab ? 'on' : '') + '"><span class="ic">' + t[1] + '</span>' + t[2] + '</button>'; }).join('') +
      '</nav><div id="fabwrap"></div>';
    shell(html);
    Array.prototype.forEach.call(document.querySelectorAll('nav.tabs button'), function (b) {
      b.onclick = function () { tab = b.dataset.tab; renderHome(); window.scrollTo(0, 0); };
    });
    ({ missions: isHead() ? viewHeadMissions : viewMemberMissions, team: viewTeam, report: viewReport, log: viewLog, profile: viewProfile })[tab]();
  }
  function fab(fn) { $('fabwrap').innerHTML = '<button class="fab" id="fab">+</button>'; $('fab').onclick = fn; }

  function missionCard(t, opts) {
    var st = stateOf(t), b = BADGE[st], now = Date.now();
    var cls = st === 'ontime' || st === 'late' ? 'done' : st === 'overdue' ? 'overdue' : st === 'progress' ? 'progress' : '';
    if (!cls && t.deadline && t.deadline - now < 3 * 3600e3) cls = 'soon';
    var timing = '';
    if (t.status === 'done') timing = 'Completed: <b>' + fmt(t.doneAt) + '</b>' + (st === 'late' ? ' (' + dur(t.doneAt - t.deadline) + ' late)' : ' (on time)');
    else if (st === 'overdue') timing = '<b style="color:#ef8b73">Overdue by ' + dur(now - t.deadline) + '</b>';
    else if (t.deadline) timing = 'Time left: <b>' + dur(t.deadline - now) + '</b>';
    var who = opts.showWho ? '&#127894; <b>' + esc(displayName(D.users[t.uid])) + '</b><br>' : '';
    var h = '<div class="card ' + cls + '"><span class="badge ' + b[0] + '">' + b[1] + '</span>' +
      '<h3>' + (opts.isNew ? '<span class="new">NEW</span>' : '') + esc(t.title) + '</h3>' +
      (t.details ? '<div class="det">' + esc(t.details) + '</div>' : '') +
      '<div class="meta">' + who + 'Start: <b>' + fmt(t.start) + '</b> &nbsp;&middot;&nbsp; Deadline: <b>' + fmt(t.deadline) + '</b><br>' + timing + '</div>';
    h += '<div class="acts">' + (opts.actions || '') + '</div></div>';
    return h;
  }

  // ---------- commander: missions ----------
  function viewHeadMissions() {
    var ms = members();
    var list = allMissions().filter(function (t) { return D.users[t.uid] && D.users[t.uid].active; });
    if (filters.member !== 'all') list = list.filter(function (t) { return t.uid === filters.member; });
    if (filters.status === 'active') list = list.filter(function (t) { return t.status !== 'done'; });
    else if (filters.status === 'done') list = list.filter(function (t) { return t.status === 'done'; });
    else if (filters.status === 'overdue') list = list.filter(function (t) { return stateOf(t) === 'overdue'; });
    list.sort(function (a, b) {
      if (filters.status === 'done') return (b.doneAt || 0) - (a.doneAt || 0);
      return (a.deadline || 0) - (b.deadline || 0);
    });

    var h = '<div class="sec-title"><h2 class="stencil">Missions</h2><button class="btn sm ghost" id="refresh">&#8635; Refresh</button></div>';
    h += '<div class="chips">' + [['active', 'Active'], ['overdue', 'Overdue'], ['done', 'Completed'], ['all', 'All']].map(function (c) {
      return '<button class="chip ' + (filters.status === c[0] ? 'on' : '') + '" data-st="' + c[0] + '">' + c[1] + '</button>'; }).join('') + '</div>';
    if (ms.length) {
      h += '<div class="chips"><button class="chip ' + (filters.member === 'all' ? 'on' : '') + '" data-m="all">All soldiers</button>' +
        ms.map(function (m) { return '<button class="chip ' + (filters.member === m.uid ? 'on' : '') + '" data-m="' + m.uid + '">' + esc(m.name) + '</button>'; }).join('') + '</div>';
    }
    if (!ms.length) {
      h += '<div class="empty"><div class="big">&#129686;</div>No soldiers yet.<br>Go to <b>Team</b> to add your members first.</div>';
    } else if (!list.length) {
      h += '<div class="empty"><div class="big">&#127919;</div>No missions here.<br>Tap <b>+</b> to assign a mission.</div>';
    } else {
      h += list.map(function (t) {
        return missionCard(t, { showWho: true, actions: '<button class="btn sm ghost" data-edit="' + t.uid + '|' + t.id + '">&#9998; Edit</button><button class="btn sm ghost" data-del="' + t.uid + '|' + t.id + '" style="color:#ef8b73">&#128465; Delete</button>' });
      }).join('');
    }
    $('main').innerHTML = h;
    bindChips(viewHeadMissions);
    $('refresh').onclick = refresh;
    if (ms.length) fab(function () { missionForm(null); });
    each('[data-edit]', function (b) { b.onclick = function () { var p = b.dataset.edit.split('|'); var t = D.tasks[p[0]][p[1]]; t.uid = p[0]; t.id = p[1]; missionForm(t); }; });
    each('[data-del]', function (b) {
      b.onclick = function () {
        var p = b.dataset.del.split('|'), t = D.tasks[p[0]][p[1]];
        if (!confirm('Delete mission "' + t.title + '"?')) return;
        db('DELETE', 'tasks/' + p[0] + '/' + p[1]).then(function () { delete D.tasks[p[0]][p[1]]; toast('Mission deleted'); afterChange(); }).catch(showErr);
      };
    });
  }
  function each(sel, fn) { Array.prototype.forEach.call(document.querySelectorAll(sel), fn); }
  function bindChips(rerender) {
    each('[data-st]', function (c) { c.onclick = function () { filters.status = c.dataset.st; rerender(); }; });
    each('[data-m]', function (c) { c.onclick = function () { filters.member = c.dataset.m; rerender(); }; });
    each('[data-p]', function (c) { c.onclick = function () { filters.period = c.dataset.p; rerender(); }; });
  }
  function showErr(e) { toast(e.offline ? 'No internet. Try again when connected.' : e.message); }
  function afterChange() { store.set(cacheKey(), JSON.stringify(D)); setReminders(); renderHome(); }
  function refresh() {
    var b = $('refresh'); busy(b, true);
    loadAll().then(function () { renderHome(); toast('Updated'); }).catch(function (e) { busy(b, false); if (e.inactive) return logout(); showErr(e); });
  }

  // ---------- modal ----------
  function openSheet(html) { $('sheet').innerHTML = html; $('modal').classList.remove('hidden'); }
  function closeSheet() { $('modal').classList.add('hidden'); $('sheet').innerHTML = ''; }
  $('modal').addEventListener('click', function (e) { if (e.target.id === 'modal') closeSheet(); });
  window.appBack = function () { if (!$('modal').classList.contains('hidden')) { closeSheet(); return true; } return false; };

  function missionForm(t) {
    var ms = members(), now = Date.now();
    var startV = t ? t.start : now, deadV = t ? t.deadline : now + 24 * 3600e3;
    openSheet('<h2 class="stencil">' + (t ? '&#9998; Edit mission' : '&#127919; Assign mission') + '</h2>' +
      '<label class="f">Soldier</label><select class="i" id="m_who">' + ms.map(function (m) {
        return '<option value="' + m.uid + '"' + ((t ? t.uid : filters.member) === m.uid ? ' selected' : '') + '>' + esc(displayName(m)) + '</option>'; }).join('') + '</select>' +
      '<label class="f">Mission / work</label><input class="i" id="m_title" maxlength="100" value="' + esc(t ? t.title : '') + '" placeholder="e.g. Prepare equipment report">' +
      '<label class="f">Details (optional)</label><textarea class="i" id="m_det" maxlength="1000" placeholder="Instructions...">' + esc(t ? t.details || '' : '') + '</textarea>' +
      '<label class="f">Start</label><input class="i" type="datetime-local" id="m_start" value="' + toInput(startV) + '">' +
      '<label class="f">Deadline</label><input class="i" type="datetime-local" id="m_dead" value="' + toInput(deadV) + '">' +
      '<button class="btn khaki full" id="m_save">' + (t ? 'Save changes' : '&#9733; Assign mission') + '</button>' +
      '<button class="btn ghost full" id="m_cancel" style="margin-top:8px">Cancel</button><div class="err" id="m_err"></div>');
    $('m_cancel').onclick = closeSheet;
    $('m_save').onclick = function () {
      var who = $('m_who').value, title = $('m_title').value.trim(), det = $('m_det').value.trim();
      var start = fromInput($('m_start').value), dead = fromInput($('m_dead').value), err = $('m_err');
      if (!title) return err.textContent = 'Enter the mission.';
      if (!dead) return err.textContent = 'Set a deadline.';
      if (start && dead <= start) return err.textContent = 'Deadline must be after the start time.';
      var obj = { title: title, details: det, start: start || Date.now(), deadline: dead,
        status: t ? t.status : 'pending', doneAt: t ? (t.doneAt || null) : null, createdAt: t ? (t.createdAt || Date.now()) : Date.now() };
      var id = t ? t.id : newId(), b = this; busy(b, true);
      var p = Promise.resolve();
      if (t && t.uid !== who) p = db('DELETE', 'tasks/' + t.uid + '/' + t.id).then(function () { delete D.tasks[t.uid][t.id]; obj.status = 'pending'; obj.doneAt = null; });
      p.then(function () { return db('PUT', 'tasks/' + who + '/' + id, obj); }).then(function () {
        if (!D.tasks[who]) D.tasks[who] = {};
        D.tasks[who][id] = obj; closeSheet(); toast(t ? 'Mission updated' : 'Mission assigned to ' + D.users[who].name); afterChange();
      }).catch(function (e) { busy(b, false); err.textContent = e.offline ? 'No internet.' : e.message; });
    };
  }

  // ---------- soldier: missions ----------
  function viewMemberMissions() {
    var seenKey = 'seen_' + sess.uid, seen = {};
    try { seen = JSON.parse(store.get(seenKey) || '{}') || {}; } catch (e) {}
    var list = allMissions();
    var active = list.filter(function (t) { return t.status !== 'done'; }).sort(function (a, b) { return a.deadline - b.deadline; });
    var done = list.filter(function (t) { return t.status === 'done'; }).sort(function (a, b) { return (b.doneAt || 0) - (a.doneAt || 0); });
    var h = '<div class="sec-title"><h2 class="stencil">My missions</h2><button class="btn sm ghost" id="refresh">&#8635; Refresh</button></div>';
    if (!list.length) h += '<div class="empty"><div class="big">&#127919;</div>No missions assigned yet.<br>Your commander\'s orders will appear here.</div>';
    h += active.map(function (t) {
      var acts = t.status === 'pending'
        ? '<button class="btn sm" data-set="' + t.id + '|progress">&#9654; Start</button><button class="btn sm khaki" data-set="' + t.id + '|done">&#10004; Mark complete</button>'
        : '<button class="btn sm khaki" data-set="' + t.id + '|done">&#10004; Mark complete</button><button class="btn sm ghost" data-set="' + t.id + '|pending">Not started</button>';
      return missionCard(t, { isNew: !seen[t.id], actions: acts });
    }).join('');
    if (done.length) {
      h += '<div class="sec-title" style="margin-top:18px"><h2 class="stencil">Completed (' + done.length + ')</h2></div>';
      h += done.map(function (t) { return missionCard(t, { actions: '<button class="btn sm ghost" data-set="' + t.id + '|progress">&#8630; Undo</button>' }); }).join('');
    }
    $('main').innerHTML = h;
    $('refresh').onclick = refresh;
    list.forEach(function (t) { seen[t.id] = 1; });
    store.set(seenKey, JSON.stringify(seen));
    each('[data-set]', function (b) {
      b.onclick = function () {
        var p = b.dataset.set.split('|'), id = p[0], st = p[1], uid = sess.uid, t = D.tasks[uid][id];
        if (st === 'done' && !confirm('Mark "' + t.title + '" as complete?')) return;
        var doneAt = st === 'done' ? Date.now() : null;
        busy(b, true);
        db('PUT', 'tasks/' + uid + '/' + id + '/status', st).then(function () { return db('PUT', 'tasks/' + uid + '/' + id + '/doneAt', doneAt); })
          .then(function () { t.status = st; t.doneAt = doneAt; toast(st === 'done' ? 'Mission complete! ★' : 'Updated'); afterChange(); })
          .catch(function (e) { busy(b, false); showErr(e); });
      };
    });
  }

  // ---------- commander: team ----------
  function viewTeam() {
    var ms = members(), all = allMissions();
    var h = '<div class="sec-title"><h2 class="stencil">Team (' + ms.length + ')</h2><button class="btn sm ghost" id="refresh">&#8635; Refresh</button></div>';
    if (!ms.length) h += '<div class="empty"><div class="big">&#129686;</div>No soldiers yet.<br>Tap <b>+</b> to add a member and give them a username &amp; password.</div>';
    h += ms.map(function (m) {
      var mine = all.filter(function (t) { return t.uid === m.uid; });
      var act = mine.filter(function (t) { return t.status !== 'done'; }).length;
      var od = mine.filter(function (t) { return stateOf(t) === 'overdue'; }).length;
      return '<div class="card"><div class="soldier"><div class="avatar camo">' + esc(initials(m.name)) + '</div><div style="flex:1;min-width:0">' +
        '<div class="nm">' + esc(displayName(m)) + '</div><div class="un">@' + esc(m.username) + ' &middot; ' + act + ' active' + (od ? ' &middot; <span style="color:#ef8b73">' + od + ' overdue</span>' : '') + '</div></div></div>' +
        '<div class="acts"><button class="btn sm ghost" data-ed="' + m.uid + '">&#9998; Edit</button><button class="btn sm ghost" data-as="' + m.uid + '">&#127919; Assign</button>' +
        '<button class="btn sm ghost" data-rm="' + m.uid + '" style="color:#ef8b73">Remove</button></div></div>';
    }).join('');
    $('main').innerHTML = h;
    $('refresh').onclick = refresh;
    fab(addMemberForm);
    each('[data-ed]', function (b) { b.onclick = function () { editNameForm(b.dataset.ed); }; });
    each('[data-as]', function (b) { b.onclick = function () { filters.member = b.dataset.as; missionForm(null); }; });
    each('[data-rm]', function (b) {
      b.onclick = function () {
        var uid = b.dataset.rm, u = D.users[uid];
        if (!confirm('Remove ' + u.name + ' from the team?\n\nThey will no longer be able to log in, and their missions will be deleted.')) return;
        db('PUT', 'users/' + uid + '/active', false).then(function () { return db('DELETE', 'tasks/' + uid); })
          .then(function () { u.active = false; delete D.tasks[uid]; toast(u.name + ' removed'); afterChange(); }).catch(showErr);
      };
    });
  }

  function addMemberForm() {
    openSheet('<h2 class="stencil">&#129686; Add soldier</h2>' +
      '<div class="row2"><div><label class="f">Rank (optional)</label><input class="i" id="a_rank" maxlength="20" placeholder="e.g. Sep"></div>' +
      '<div><label class="f">Full name</label><input class="i" id="a_name" maxlength="40"></div></div>' +
      '<label class="f">Username (they log in with this)</label><input class="i" id="a_user" autocapitalize="none" autocomplete="off" maxlength="20" placeholder="e.g. ravi01">' +
      '<label class="f">Password</label><input class="i" id="a_pass" autocomplete="off" placeholder="at least 6 characters">' +
      '<button class="btn khaki full" id="a_go">&#9733; Create account</button><button class="btn ghost full" id="a_cancel" style="margin-top:8px">Cancel</button><div class="err" id="a_err"></div>');
    $('a_cancel').onclick = closeSheet;
    $('a_go').onclick = function () {
      var name = $('a_name').value.trim(), rank = $('a_rank').value.trim(), user = $('a_user').value.trim().toLowerCase(), pass = $('a_pass').value, err = $('a_err');
      err.textContent = '';
      if (!name) return err.textContent = 'Enter their name.';
      if (!validUser(user)) return err.textContent = 'Username: 3-20 small letters, numbers, _ or .';
      if (pass.length < 6) return err.textContent = 'Password must be at least 6 characters.';
      var b = this; busy(b, true);
      authCall('signUp', { email: emailOf(user), password: pass, returnSecureToken: true }).then(function (r) {
        var rec = { username: user, name: name, rank: rank, role: 'member', active: true, createdAt: Date.now() };
        return db('PUT', 'users/' + r.localId, rec).then(function () { D.users[r.localId] = rec; });
      }).then(function () {
        store.set(cacheKey(), JSON.stringify(D));
        openSheet('<h2 class="stencil">&#10004; Account created</h2><p class="note">Give these login details to <b>' + esc(name) + '</b>. Write them down &ndash; the password is not shown again.</p>' +
          '<div class="creds"><b>Username:</b> ' + esc(user) + '<br><b>Password:</b> ' + esc(pass) + '</div><button class="btn khaki full" id="a_done">Done</button>');
        $('a_done').onclick = function () { closeSheet(); renderHome(); };
      }).catch(function (e) { busy(b, false); err.textContent = e.offline ? 'No internet.' : e.message; });
    };
  }

  function editNameForm(uid) {
    var u = D.users[uid];
    openSheet('<h2 class="stencil">&#9998; Edit details</h2>' +
      '<div class="row2"><div><label class="f">Rank</label><input class="i" id="e_rank" maxlength="20" value="' + esc(u.rank || '') + '"></div>' +
      '<div><label class="f">Name</label><input class="i" id="e_name" maxlength="40" value="' + esc(u.name) + '"></div></div>' +
      '<p class="note">Username <b>@' + esc(u.username) + '</b> cannot be changed.</p>' +
      '<button class="btn khaki full" id="e_go">Save</button><button class="btn ghost full" id="e_cancel" style="margin-top:8px">Cancel</button><div class="err" id="e_err"></div>');
    $('e_cancel').onclick = closeSheet;
    $('e_go').onclick = function () {
      var name = $('e_name').value.trim(), rank = $('e_rank').value.trim();
      if (!name) return $('e_err').textContent = 'Name cannot be empty.';
      var b = this; busy(b, true);
      db('PUT', 'users/' + uid + '/name', name).then(function () { return db('PUT', 'users/' + uid + '/rank', rank); }).then(function () {
        u.name = name; u.rank = rank; if (uid === sess.uid) D.me = u; closeSheet(); toast('Saved'); afterChange();
      }).catch(function (e) { busy(b, false); $('e_err').textContent = e.offline ? 'No internet.' : e.message; });
    };
  }

  // ---------- commander: report ----------
  function viewReport() {
    var now = Date.now(), ms = members();
    var periods = [['all', 'All time'], ['7', 'Last 7 days'], ['30', 'Last 30 days']];
    var from = filters.period === 'all' ? 0 : now - (+filters.period) * 864e5;
    var all = allMissions().filter(function (t) { return D.users[t.uid] && D.users[t.uid].active && (t.deadline || 0) >= from; });
    var cnt = function (arr) {
      var c = { total: arr.length, ontime: 0, late: 0, overdue: 0, progress: 0, pending: 0 };
      arr.forEach(function (t) { c[stateOf(t, now)]++; }); return c;
    };
    var T = cnt(all), doneN = T.ontime + T.late;
    var pct = doneN ? Math.round(T.ontime / doneN * 100) : 0;
    var h = '<div class="sec-title"><h2 class="stencil">Mission report</h2><button class="btn sm ghost" id="refresh">&#8635; Refresh</button></div>';
    h += '<div class="chips">' + periods.map(function (p) { return '<button class="chip ' + (filters.period === p[0] ? 'on' : '') + '" data-p="' + p[0] + '">' + p[1] + '</button>'; }).join('') + '</div>';
    h += '<div class="stats"><div class="stat"><div class="n">' + T.total + '</div><div class="l">Missions</div></div>' +
      '<div class="stat g"><div class="n">' + doneN + '</div><div class="l">Completed</div></div>' +
      '<div class="stat a"><div class="n">' + (doneN ? pct + '%' : '-') + '</div><div class="l">On time</div></div>' +
      '<div class="stat r"><div class="n">' + T.overdue + '</div><div class="l">Overdue</div></div></div>';
    if (!ms.length) h += '<div class="empty">Add soldiers in <b>Team</b> to see their reports.</div>';
    h += ms.map(function (m) {
      var mine = all.filter(function (t) { return t.uid === m.uid; }), c = cnt(mine);
      var seg = function (n, col) { return n ? '<i style="width:' + (n / c.total * 100) + '%;background:' + col + '"></i>' : ''; };
      var rows = mine.sort(function (a, b) { return (b.deadline || 0) - (a.deadline || 0); }).map(function (t) {
        var st = stateOf(t, now), s;
        if (st === 'ontime') s = '<span style="color:#a9c75c">&#10004; On time</span><br>' + fmt(t.doneAt);
        else if (st === 'late') s = '<span style="color:#e9a35c">&#10004; Late ' + dur(t.doneAt - t.deadline) + '</span><br>' + fmt(t.doneAt);
        else if (st === 'overdue') s = '<span style="color:#ef8b73">&#10008; Overdue</span><br>due ' + fmt(t.deadline);
        else s = '<span>' + (st === 'progress' ? 'In progress' : 'Pending') + '</span><br>due ' + fmt(t.deadline);
        return '<div class="rrow"><div class="t">' + esc(t.title) + '</div><div class="s">' + s + '</div></div>';
      }).join('');
      return '<div class="card"><div class="soldier"><div class="avatar camo">' + esc(initials(m.name)) + '</div><div style="flex:1">' +
        '<div class="nm">' + esc(displayName(m)) + '</div><div class="un">' + (c.ontime + c.late) + ' of ' + c.total + ' completed</div></div></div>' +
        (c.total ? '<div class="bar">' + seg(c.ontime, 'var(--green)') + seg(c.late, '#b07a35') + seg(c.progress, 'var(--blue)') + seg(c.pending, '#5b6440') + seg(c.overdue, 'var(--red)') + '</div>' +
          '<div class="legend"><span style="--c:var(--green)">On time ' + c.ontime + '</span><span style="--c:#b07a35">Late ' + c.late + '</span>' +
          '<span style="--c:var(--blue)">In progress ' + c.progress + '</span><span style="--c:#5b6440">Pending ' + c.pending + '</span><span style="--c:var(--red)">Overdue ' + c.overdue + '</span></div>' +
          '<button class="toggle" data-tg="' + m.uid + '">Show missions</button><div class="rlist hidden" id="rl_' + m.uid + '">' + rows + '</div>'
          : '<div class="note">No missions in this period.</div>') + '</div>';
    }).join('');
    $('main').innerHTML = h;
    $('refresh').onclick = refresh;
    bindChips(viewReport);
    each('[data-tg]', function (b) { b.onclick = function () { var el = $('rl_' + b.dataset.tg); el.classList.toggle('hidden'); b.textContent = el.classList.contains('hidden') ? 'Show missions' : 'Hide missions'; }; });
  }

  // ---------- personal log (private) ----------
  function viewLog() {
    var keys = Object.keys(D.personal || {});
    var items = keys.map(function (k) { var p = D.personal[k]; p.id = k; return p; }).sort(function (a, b) {
      if (!!a.done !== !!b.done) return a.done ? 1 : -1;
      return (a.time || 9e15) - (b.time || 9e15);
    });
    var h = '<div class="sec-title"><h2 class="stencil">My personal log</h2></div>' +
      '<div class="lock">&#128274; Private &ndash; only you can see this. ' + (isHead() ? 'Your soldiers cannot see it.' : 'Your commander and team cannot see it.') + '</div>';
    if (!items.length) h += '<div class="empty"><div class="big">&#128211;</div>Add your own tasks and notes here.<br>Tap <b>+</b> to add one.</div>';
    h += items.map(function (p) {
      return '<div class="ptask ' + (p.done ? 'done' : '') + '"><button class="ck" data-ck="' + p.id + '">' + (p.done ? '&#10003;' : '') + '</button>' +
        '<div class="pt"><div>' + esc(p.title) + '</div>' + (p.time ? '<div class="pm">&#9200; ' + fmt(p.time) + (p.done ? '' : ' &middot; reminder ' + REMIND_MIN + ' min before') + '</div>' : '') + '</div>' +
        '<button class="x" data-px="' + p.id + '">&#10005;</button></div>';
    }).join('');
    if (items.some(function (p) { return p.done; })) h += '<button class="btn ghost full" id="clr">Clear completed</button>';
    $('main').innerHTML = h;
    fab(personalForm);
    var save = function (id, val) { return db(val === null ? 'DELETE' : 'PUT', 'personal/' + sess.uid + '/' + id, val === null ? undefined : val); };
    each('[data-ck]', function (b) {
      b.onclick = function () {
        var p = D.personal[b.dataset.ck], copy = { title: p.title, time: p.time || null, done: !p.done };
        save(b.dataset.ck, copy).then(function () { p.done = copy.done; afterChange(); }).catch(showErr);
      };
    });
    each('[data-px]', function (b) {
      b.onclick = function () { var id = b.dataset.px; save(id, null).then(function () { delete D.personal[id]; afterChange(); }).catch(showErr); };
    });
    if ($('clr')) $('clr').onclick = function () {
      var ids = items.filter(function (p) { return p.done; }).map(function (p) { return p.id; });
      Promise.all(ids.map(function (id) { return save(id, null); })).then(function () { ids.forEach(function (id) { delete D.personal[id]; }); afterChange(); }).catch(showErr);
    };
  }

  function personalForm() {
    openSheet('<h2 class="stencil">&#128211; Add to my log</h2>' +
      '<label class="f">Task / note</label><input class="i" id="p_title" maxlength="120" placeholder="e.g. Call home, PT at 6">' +
      '<label class="f">Time (optional &ndash; you get a reminder ' + REMIND_MIN + ' min before)</label><input class="i" type="datetime-local" id="p_time">' +
      '<button class="btn khaki full" id="p_go">Add</button><button class="btn ghost full" id="p_cancel" style="margin-top:8px">Cancel</button><div class="err" id="p_err"></div>');
    $('p_cancel').onclick = closeSheet;
    $('p_go').onclick = function () {
      var title = $('p_title').value.trim(), time = fromInput($('p_time').value);
      if (!title) return $('p_err').textContent = 'Type something first.';
      var id = newId(), obj = { title: title, time: time, done: false }, b = this; busy(b, true);
      db('PUT', 'personal/' + sess.uid + '/' + id, obj).then(function () {
        if (!D.personal) D.personal = {};
        D.personal[id] = obj; closeSheet(); toast(time && time - REMIND_MIN * 60000 > Date.now() ? 'Added – reminder set' : 'Added'); afterChange();
      }).catch(function (e) { busy(b, false); $('p_err').textContent = e.offline ? 'No internet.' : e.message; });
    };
  }

  // ---------- profile ----------
  function viewProfile() {
    var me = D.me;
    var h = '<div class="sec-title"><h2 class="stencil">Profile</h2></div>' +
      '<div class="tag"><div class="big">' + esc(me.name) + '</div><div>' + esc(me.rank || (isHead() ? 'Commander' : 'Soldier')) + '</div>' +
      '<div>ID: @' + esc(me.username) + '</div><div>Unit: ' + esc(D.config.teamName || '') + '</div><div>Role: ' + (isHead() ? 'Commander' : 'Soldier') + '</div></div>';
    if (isHead()) {
      h += '<button class="btn ghost full" id="pf_name">&#9998; Edit my name / rank</button>' +
        '<button class="btn ghost full" id="pf_team" style="margin-top:8px">&#9733; Rename unit</button>';
    } else {
      h += '<p class="note" style="text-align:center">Only your commander can change your name.</p>';
    }
    h += '<button class="btn ghost full" id="pf_pass" style="margin-top:8px">&#128273; Change password</button>' +
      '<button class="btn red full" id="pf_out">Log out</button>';
    $('main').innerHTML = h;
    if (isHead()) {
      $('pf_name').onclick = function () { editNameForm(sess.uid); };
      $('pf_team').onclick = function () {
        openSheet('<h2 class="stencil">Rename unit</h2><label class="f">Unit / team name</label><input class="i" id="t_name" maxlength="40" value="' + esc(D.config.teamName || '') + '">' +
          '<button class="btn khaki full" id="t_go">Save</button><button class="btn ghost full" id="t_cancel" style="margin-top:8px">Cancel</button><div class="err" id="t_err"></div>');
        $('t_cancel').onclick = closeSheet;
        $('t_go').onclick = function () {
          var n = $('t_name').value.trim(); if (!n) return;
          var b = this; busy(b, true);
          db('PUT', 'config/teamName', n).then(function () { D.config.teamName = n; closeSheet(); toast('Unit renamed'); afterChange(); })
            .catch(function (e) { busy(b, false); $('t_err').textContent = e.message; });
        };
      };
    }
    $('pf_pass').onclick = function () {
      openSheet('<h2 class="stencil">&#128273; Change password</h2><label class="f">New password</label><input class="i" type="password" id="c_p1">' +
        '<label class="f">Type it again</label><input class="i" type="password" id="c_p2">' +
        '<button class="btn khaki full" id="c_go">Change password</button><button class="btn ghost full" id="c_cancel" style="margin-top:8px">Cancel</button><div class="err" id="c_err"></div>');
      $('c_cancel').onclick = closeSheet;
      $('c_go').onclick = function () {
        var p1 = $('c_p1').value, p2 = $('c_p2').value, err = $('c_err');
        if (p1.length < 6) return err.textContent = 'At least 6 characters.';
        if (p1 !== p2) return err.textContent = 'The two passwords do not match.';
        var b = this; busy(b, true);
        token().then(function (t) { return authCall('update', { idToken: t, password: p1, returnSecureToken: true }); }).then(function (r) {
          sess.idToken = r.idToken; sess.refreshToken = r.refreshToken; sess.exp = Date.now() + (+r.expiresIn || 3600) * 1000; saveSess();
          closeSheet(); toast('Password changed');
        }).catch(function (e) {
          busy(b, false);
          err.textContent = /CREDENTIAL_TOO_OLD|LOGIN_AGAIN/.test(e.raw || '') ? 'For safety, log out and log in again, then change your password.' : (e.offline ? 'No internet.' : e.message);
        });
      };
    };
    $('pf_out').onclick = function () { if (confirm('Log out?')) logout(); };
  }

  // ======================= start =======================
  window.onAppResume = function () {
    if (!sess || !D.me) return;
    loadAll().then(function () { if ($('modal').classList.contains('hidden')) renderHome(); }).catch(function (e) { if (e.inactive) logout(); });
  };
  setInterval(function () { if (sess && D.me && document.visibilityState !== 'hidden' && $('modal').classList.contains('hidden')) window.onAppResume(); }, 90000);

  function boot() {
    if (!KEY || !DB || /PASTE/i.test(KEY + DB)) return renderConfigMissing();
    var s = store.get('session');
    if (s) {
      try { sess = JSON.parse(s); } catch (e) { sess = null; }
      if (sess) {
        return loadAll().then(function () { tab = 'missions'; renderHome(); }).catch(function (e) {
          sess = null; saveSess();
          renderLogin(e.inactive ? e.message : (e.offline ? 'No internet. Connect to log in.' : 'Please log in again.'));
        });
      }
    }
    dbPublic('config').then(function (cfg) {
      D.config = cfg || {};
      if (!cfg || !cfg.headUid) renderSetup(); else renderLogin();
    }).catch(function (e) {
      renderLogin(e.offline ? 'No internet. Connect to log in.' : (e.code === 401 ? 'Setup error: Firebase rules not published yet.' : e.message));
    });
  }
  boot();
})();
</script>
</body>
</html>
EOF_FILE
cat > app/src/main/java/com/army/taskforce/AlarmReceiver.java << 'EOF_FILE'
package com.army.taskforce;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.media.AudioAttributes;
import android.media.RingtoneManager;
import android.os.Build;

/** Shows the reminder notification on the screen when an alarm goes off. */
public class AlarmReceiver extends BroadcastReceiver {

    static final String CHANNEL = "taskforce_reminders";

    static void createChannel(Context c) {
        if (Build.VERSION.SDK_INT < 26) return;
        NotificationManager nm = (NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE);
        NotificationChannel ch = new NotificationChannel(CHANNEL, "Mission reminders", NotificationManager.IMPORTANCE_HIGH);
        ch.setDescription("Alerts 5 minutes before deadlines and personal tasks");
        ch.enableVibration(true);
        ch.setVibrationPattern(new long[]{0, 600, 250, 600, 250, 600});
        ch.enableLights(true);
        ch.setLockscreenVisibility(Notification.VISIBILITY_PUBLIC);
        AudioAttributes aa = new AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ALARM)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build();
        ch.setSound(RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION), aa);
        nm.createNotificationChannel(ch);
    }

    @Override
    public void onReceive(Context c, Intent intent) {
        createChannel(c);
        int nid = intent.getIntExtra("nid", 1);
        String title = intent.getStringExtra("title");
        String body = intent.getStringExtra("body");

        PendingIntent open = PendingIntent.getActivity(c, 0, new Intent(c, MainActivity.class),
                PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);

        Notification.Builder b = Build.VERSION.SDK_INT >= 26
                ? new Notification.Builder(c, CHANNEL)
                : new Notification.Builder(c);
        b.setSmallIcon(android.R.drawable.ic_popup_reminder)
                .setContentTitle(title == null ? "Reminder" : title)
                .setContentText(body == null ? "" : body)
                .setStyle(new Notification.BigTextStyle().bigText(body == null ? "" : body))
                .setCategory(Notification.CATEGORY_REMINDER)
                .setVisibility(Notification.VISIBILITY_PUBLIC)
                .setColor(0xFF4B5320)
                .setAutoCancel(true)
                .setContentIntent(open);
        if (Build.VERSION.SDK_INT < 26) {
            b.setPriority(Notification.PRIORITY_MAX);
            b.setDefaults(Notification.DEFAULT_ALL);
        }
        NotificationManager nm = (NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE);
        try {
            nm.notify(nid, b.build());
        } catch (SecurityException ignored) { }
    }
}
EOF_FILE
cat > app/src/main/java/com/army/taskforce/BootReceiver.java << 'EOF_FILE'
package com.army.taskforce;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

/** Phones forget alarms after a restart, so set them again. */
public class BootReceiver extends BroadcastReceiver {
    @Override
    public void onReceive(Context c, Intent intent) {
        Reminders.scheduleStored(c);
    }
}
EOF_FILE
cat > app/src/main/java/com/army/taskforce/Bridge.java << 'EOF_FILE'
package com.army.taskforce;

import android.app.Activity;
import android.content.Context;
import android.content.SharedPreferences;
import android.webkit.JavascriptInterface;
import android.webkit.WebView;

import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;

/** Lets the app screens (HTML) save data on the phone, use the internet and set reminders. */
public class Bridge {

    private final Activity act;
    private final WebView web;
    private final SharedPreferences prefs;

    Bridge(Activity act, WebView web) {
        this.act = act;
        this.web = web;
        this.prefs = act.getSharedPreferences("app", Context.MODE_PRIVATE);
    }

    @JavascriptInterface
    public String getItem(String key) {
        return prefs.getString(key, null);
    }

    @JavascriptInterface
    public void setItem(String key, String value) {
        prefs.edit().putString(key, value).apply();
    }

    @JavascriptInterface
    public void removeItem(String key) {
        prefs.edit().remove(key).apply();
    }

    @JavascriptInterface
    public void setReminders(String json) {
        Reminders.replaceAll(act, json);
    }

    @JavascriptInterface
    public void http(final int id, final String method, final String url, final String body, final String contentType) {
        new Thread(() -> {
            int code;
            String text;
            HttpURLConnection c = null;
            try {
                c = (HttpURLConnection) new URL(url).openConnection();
                c.setRequestMethod(method);
                c.setConnectTimeout(15000);
                c.setReadTimeout(25000);
                c.setUseCaches(false);
                if (body != null && !"GET".equals(method) && !"DELETE".equals(method)) {
                    c.setDoOutput(true);
                    c.setRequestProperty("Content-Type", contentType == null ? "application/json" : contentType);
                    OutputStream os = c.getOutputStream();
                    os.write(body.getBytes("UTF-8"));
                    os.close();
                }
                code = c.getResponseCode();
                InputStream is = code >= 400 ? c.getErrorStream() : c.getInputStream();
                text = is == null ? "" : readAll(is);
            } catch (Exception e) {
                code = 0;
                text = String.valueOf(e.getMessage());
            } finally {
                if (c != null) c.disconnect();
            }
            final String js = "window.__httpDone(" + id + "," + code + "," + JSONObject.quote(text) + ")";
            act.runOnUiThread(() -> web.evaluateJavascript(js, null));
        }).start();
    }

    private static String readAll(InputStream is) throws Exception {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        byte[] buf = new byte[8192];
        int n;
        while ((n = is.read(buf)) > 0) out.write(buf, 0, n);
        is.close();
        return out.toString("UTF-8");
    }
}
EOF_FILE
cat > app/src/main/java/com/army/taskforce/MainActivity.java << 'EOF_FILE'
package com.army.taskforce;

import android.annotation.SuppressLint;
import android.app.Activity;
import android.content.pm.PackageManager;
import android.graphics.Color;
import android.os.Build;
import android.os.Bundle;
import android.webkit.WebChromeClient;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;

public class MainActivity extends Activity {

    private WebView web;

    @SuppressLint({"SetJavaScriptEnabled", "AddJavascriptInterface"})
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        getWindow().setStatusBarColor(Color.parseColor("#161B0F"));
        getWindow().setNavigationBarColor(Color.parseColor("#10140A"));

        web = new WebView(this);
        web.setBackgroundColor(Color.parseColor("#161B0F"));
        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setAllowFileAccess(true);
        s.setTextZoom(100);
        web.setWebChromeClient(new WebChromeClient());
        web.setWebViewClient(new WebViewClient());
        web.addJavascriptInterface(new Bridge(this, web), "Android");
        web.loadUrl("file:///android_asset/index.html");
        setContentView(web);

        AlarmReceiver.createChannel(this);
        if (Build.VERSION.SDK_INT >= 33
                && checkSelfPermission("android.permission.POST_NOTIFICATIONS") != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(new String[]{"android.permission.POST_NOTIFICATIONS"}, 1);
        }
    }

    @Override
    protected void onResume() {
        super.onResume();
        if (web != null) web.evaluateJavascript("window.onAppResume && window.onAppResume()", null);
    }

    @Override
    public void onBackPressed() {
        web.evaluateJavascript("(window.appBack && window.appBack()) ? 1 : 0", value -> {
            if (!"1".equals(value)) finish();
        });
    }
}
EOF_FILE
cat > app/src/main/java/com/army/taskforce/Reminders.java << 'EOF_FILE'
package com.army.taskforce;

import android.app.AlarmManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Build;

import org.json.JSONArray;
import org.json.JSONObject;

/** Keeps the list of upcoming reminders and sets a system alarm for each one. */
public class Reminders {

    private static SharedPreferences prefs(Context c) {
        return c.getSharedPreferences("reminders", Context.MODE_PRIVATE);
    }

    private static PendingIntent intent(Context c, int id, String title, String body) {
        Intent i = new Intent(c, AlarmReceiver.class);
        i.setAction("REMIND");
        i.putExtra("nid", id);
        if (title != null) i.putExtra("title", title);
        if (body != null) i.putExtra("body", body);
        return PendingIntent.getBroadcast(c, id, i, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
    }

    public static synchronized void replaceAll(Context c, String json) {
        AlarmManager am = (AlarmManager) c.getSystemService(Context.ALARM_SERVICE);
        try {
            JSONArray old = new JSONArray(prefs(c).getString("list", "[]"));
            for (int k = 0; k < old.length(); k++) {
                am.cancel(intent(c, old.getJSONObject(k).getInt("id"), null, null));
            }
        } catch (Exception ignored) { }
        prefs(c).edit().putString("list", json == null ? "[]" : json).apply();
        scheduleStored(c);
    }

    public static synchronized void scheduleStored(Context c) {
        long now = System.currentTimeMillis();
        try {
            JSONArray a = new JSONArray(prefs(c).getString("list", "[]"));
            for (int k = 0; k < a.length(); k++) {
                JSONObject o = a.getJSONObject(k);
                long at = o.getLong("at");
                if (at <= now) continue;
                int id = o.getInt("id");
                setAlarm(c, at, intent(c, id, o.optString("title"), o.optString("body")));
            }
        } catch (Exception ignored) { }
    }

    private static void setAlarm(Context c, long at, PendingIntent pi) {
        AlarmManager am = (AlarmManager) c.getSystemService(Context.ALARM_SERVICE);
        try {
            if (Build.VERSION.SDK_INT >= 31 && !am.canScheduleExactAlarms()) {
                am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi);
            } else {
                am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi);
            }
        } catch (SecurityException e) {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi);
        }
    }
}
EOF_FILE
cat > app/src/main/res/drawable/ic_launcher.xml << 'EOF_FILE'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp" android:height="108dp"
    android:viewportWidth="108" android:viewportHeight="108">
    <path android:fillColor="#4B5320" android:pathData="M4,54a50,50 0 1,0 100,0a50,50 0 1,0 -100,0z" />
    <path android:fillColor="#3A4119" android:pathData="M20,30c10,-8 24,-6 28,4c3,8 -8,12 -18,10c-9,-2 -16,-8 -10,-14z" />
    <path android:fillColor="#6B7535" android:pathData="M64,70c10,-6 26,-2 26,8c0,8 -14,10 -22,6c-6,-3 -10,-10 -4,-14z" />
    <path android:fillColor="#2E3414" android:pathData="M70,22c8,-2 16,4 14,10c-2,6 -12,6 -16,2c-3,-4 -2,-11 2,-12z" />
    <path android:strokeColor="#C8B273" android:strokeWidth="4" android:fillColor="#00000000" android:pathData="M6,54a48,48 0 1,0 96,0a48,48 0 1,0 -96,0z" />
    <path android:fillColor="#C8B273" android:pathData="M54,22L61.8,43.3L84.4,44.1L66.6,58.1L72.8,79.9L54,67.3L35.2,79.9L41.4,58.1L23.6,44.1L46.2,43.3Z" />
</vector>
EOF_FILE
cat > build.gradle << 'EOF_FILE'
plugins { id 'com.android.application' version '8.5.2' apply false }
EOF_FILE
cat > gradle.properties << 'EOF_FILE'
org.gradle.jvmargs=-Xmx2g
EOF_FILE
cat > settings.gradle << 'EOF_FILE'
pluginManagement { repositories { google(); mavenCentral(); gradlePluginPortal() } }
dependencyResolutionManagement { repositories { google(); mavenCentral() } }
rootProject.name = "TaskForce"
include ':app'
EOF_FILE
base64 -d > app/team.keystore << 'EOF_FILE'
/u3+7QAAAAIAAAABAAAAAQAPYW5kcm9pZGRlYnVna2V5AAABon2hT/gAAAT/MIIE+zAMBgorBgEE
ASoCEQEBBIIE6aiJyFwkZiU+8qZEbTeMXFJn/Di7bExTXq0J5bJfG7AjpSsNe5sJ8d6qJlN6v/GB
xPLA0Z2s4giXi4ew/GGvA8QPF7Xh0gkjuugTEvxkU5wkGCPV8kFcCfRPCZyFb6yx5qIttMAql6UD
srtLlVjnOO4a7UPsZWTUaFNOewmr1IOeayhOqscDNcNcpASBvN1q+quYLUtraUei1dfrE5MV2nJq
xgeR2PMUo58ei96eE+ltld9qLmO9csBpops0FWRyhDqNJXFhCvETbvUpZ9OZogp4hOeoytAkugUU
9HVQakw/3aDN4OKe/1ibRiT4ZRRaDPajk8eeX+TZyCW1FNlcPItzCRUjz149M2WcPh7KS4LHvXse
kU+f7Rr4DOONs8NbZb4D1TtqSDNyxiOdKUsWUxcYkOqMw7bB6GgKHK+EEfLuwJpzObZadYzTMW9e
Eed7EtAowZ7TdivRkmA6K1TAbqk2gxd0EEq/QClAVYGw+++gbAwHNB7eI29Ws/aH8NA+0PUNqFPd
RBq/rr2PsbA92+5a1MFXuWFP+K6xP0CSrLHLlmNl1ElMdo/gzzFVIpYYFmWGOsBBEFpNypOwIQeh
mips4RQYMiIBsMMTmko2I8Wvgdk0X3His8MXC+10laQyi45AvvqLDo/kRw9/js8b3chC3G58DFJx
Peo9OX8OGZQZqpxEp6ZpRwCXKnhsGILb7SDBzdkAAtiEOZ7hLhHYpflyP1fw58iQrKxhNsj2M7iI
7GbLuRvLHEO9icYCieUW6ad5pjYp2qwVgk1Y+kyQlisdEOa/7Wur6M7dgBiHPS/buzmPXM8fThzr
wLVwwE76iYY5BXrr9x/lGCUtAmURgLY8xsXqZ6xID+fnJlyucz2Iy56mT47fEF+1wHq4I7qNAaiL
rqPByqqWlMc+qWLXcQ6Fpw58rbkCB/tGpHJPQnC316zzlpohiF//9zFd2VPa2au+xw20uHL0IxIq
8+hgU2G/cenKr7clWzcVmqHWPIKAgUalPg7dlfixOAJB+aF7jfLvtzDnLw0NdaCe1fO0yOQHolmh
zY+LUfloGDqDPA/Hw6nu5dk85lCdWxA5v88VQTeHbl5tuqOmXlAMgqDnru/pSGd6NrcKPSOk+m8V
y+PWB/Qis3xkoKtc3pywsTEEDk74boPgpgNamERiRfYc36Msba0NZMXNmSysa9TeSMbZCXsPNWzD
db85lhfTINayZJJuRRugvISVl/OJuWjffBM6YooorJOeDzI/bZxYtHHlYUyQgjdnvLtRFf1X1r/f
V0iEog+BaeUJXXavQnd1YOG6RuQ5CVABmf3dahl/u1O3Q9US8YSQdinyzQCXXa1nxqedKNkk6Ey3
FwmwVxHPqHIdtk/9lVkzxVHiexRPz+tUn7gLwEAt1mgScFWLvtFTpWGwfFoLKbVux0tASag9l6Yb
ckvYs3Z8RcXAE44HZSnuby5jEREd615+gHJyq2ehwVtNNhmQs0Lwu5cD8lV6Pg7QSqu3y3y4D4W7
AoiaU4JzKwX5Rx+0uVpSTzECfv3O6hfxex3az1C50h0DxZRZcL11Z34JL4n89weP5zvZt5XQZyMG
oTbA8Xhi2ALudPr3lwgG7zHjyq7ih5btweT/Yf3Yp5uoUswTSxD1uctMc0GQZz2znGOD9LZYDK37
2Km236NtriFZLQzs4QAAAAEABVguNTA5AAADCzCCAwcwggHvoAMCAQICCBt1HDn5mcjoMA0GCSqG
SIb3DQEBDAUAMDExCzAJBgNVBAYTAklOMQ0wCwYDVQQKEwRUZWFtMRMwEQYDVQQDEwpUYXNrIEZv
cmNlMCAXDTI2MTIxNjA2NTQxM1oYDzIwODEwOTE4MDY1NDEzWjAxMQswCQYDVQQGEwJJTjENMAsG
A1UEChMEVGVhbTETMBEGA1UEAxMKVGFzayBGb3JjZTCCASIwDQYJKoZIhvcNAQEBBQADggEPADCC
AQoCggEBAJ6HONVMi6j5w1lYUUh0ienTu4BEpbdh0g0TWXHIgsA576U3YYDuNA7m8bvHsN+4Xhtc
VEx7Qfv18V8mZdcfggmKpVE1t+7b7tEz8m0h+4a0Er9XZoovmEOgZJvC5W93eC2zCDNraMbEfp97
vyUjmCchhe43ldXKuLVkWiPB+5ivVZug3Kr5sp8GBqMWxp7bvKzZvLoxxXlTgPQlOA77MHuxpaxe
4SpVvssXKauvqOLU7X5KXgQVtwzPe+zQR8tq/Gqn73lo/VIqRAJenpLCUJi/+TeWQ0SQHke8yAlA
whTPwac/k8IfQ4JJzQqrVj6xUdXpgP2oLtW4I70SD3/eZKcCAwEAAaMhMB8wHQYDVR0OBBYEFJp9
tk9UTqaS/x6Sj6MZNcc8eiSvMA0GCSqGSIb3DQEBDAUAA4IBAQCJuvDkHtd0mlWpdknDfd4WqA23
ZqNv96c4bDGcNNjKtxQwo4NSTCWJiyYDoLdeTf527mYIsX+9zfHwtJ4LZuJLGgE8xy2D1rdolM4/
So5CupCG62gC2LJQxbCg7EhbBnN6gqSUs+wL4BeFUWKDHZbbzYs3zk9M4qbOzyXf0FT/Z1OW0yeD
Gjj5XzcDF7aVAEIkUB1OotCW9ZLxqsjbDJ4looTfRGseur57blm+LJC0bOD3l1Mz1aXhZOuQveh6
Shx54yovO80r/tXSDH39e//TiUWcx/s5y5Jr7YAQyvCCJn3I+z57lWCcmXW7zCVqtMUeY1ry8UAg
ukcGWL0lwyM/sxLWKUDu4H3fPE9O+9JGS2YDVh4=
EOF_FILE

# ---- Firebase settings from firebase-config.txt ----
KEY=""; URL=""
if [ -f firebase-config.txt ]; then
  KEY=$(grep -E '^ *API_KEY *=' firebase-config.txt | head -1 | cut -d= -f2- | tr -d '\r" ' )
  URL=$(grep -E '^ *DATABASE_URL *=' firebase-config.txt | head -1 | cut -d= -f2- | tr -d '\r" ' )
fi
if [ -z "$KEY" ] || [ -z "$URL" ] || echo "$KEY$URL" | grep -qi paste; then
  echo "::warning::firebase-config.txt is missing or not filled in. The app will show 'Setup needed'."
fi
printf 'window.CONFIG = { API_KEY: "%s", DATABASE_URL: "%s" };\n' "$KEY" "$URL" > app/src/main/assets/config.js
echo "App code created."
