// If you want to use Phoenix channels, run `mix help phx.gen.channel`
// to get started and then uncomment the line below.
// import "./user_socket.js"

// You can include dependencies in two ways.
//
// The simplest option is to put them in assets/vendor and
// import them using relative paths:
//
//     import "../vendor/some-package.js"
//
// Alternatively, you can `npm install some-package --prefix assets` and import
// them using a path starting with the package name:
//
//     import "some-package"
//

// Include phoenix_html to handle method=PUT/DELETE in forms and buttons.
import "phoenix_html"
// Establish Phoenix Socket and LiveView configuration.
import { Socket } from "phoenix"
import { LiveSocket } from "phoenix_live_view"
import topbar from "../vendor/topbar"

let Hooks = {};

const SOUND_KEY = "phx_talk_sound_enabled";

function soundEnabled() {
  return localStorage.getItem(SOUND_KEY) !== "false";
}

function setSoundEnabled(enabled) {
  localStorage.setItem(SOUND_KEY, enabled ? "true" : "false");
}

function playMessageSound() {
  if (!soundEnabled()) return;

  const AudioContext = window.AudioContext || window.webkitAudioContext;
  if (!AudioContext) return;

  const ctx = playMessageSound.ctx || new AudioContext();
  playMessageSound.ctx = ctx;

  if (ctx.state === "suspended") {
    ctx.resume().catch(() => {});
  }

  const now = ctx.currentTime;
  const gain = ctx.createGain();
  gain.connect(ctx.destination);
  gain.gain.setValueAtTime(0.0001, now);
  gain.gain.exponentialRampToValueAtTime(0.12, now + 0.01);
  gain.gain.exponentialRampToValueAtTime(0.0001, now + 0.28);

  const osc = ctx.createOscillator();
  osc.type = "sine";
  osc.frequency.setValueAtTime(880, now);
  osc.frequency.exponentialRampToValueAtTime(660, now + 0.12);
  osc.connect(gain);
  osc.start(now);
  osc.stop(now + 0.3);
}

Hooks.SoundToggle = {
  mounted() {
    this.sync();
    this.el.addEventListener("change", () => {
      setSoundEnabled(this.el.checked);
      this.sync();
    });
  },
  updated() {
    this.sync();
  },
  sync() {
    const enabled = soundEnabled();
    this.el.checked = enabled;
  }
};

Hooks.updateText = {
  mounted() {
    this.handleEvent("clear-text", () => {
      this.el.value = "";
    })
  }
};

Hooks.updateTable = {
  mounted() {
    this.scrollToBottom();

    this.el.addEventListener('scroll', () => {
      const scrollTop = this.el.scrollTop;
      if (scrollTop === 0) {
        if (this.timeout) { clearTimeout(this.timeout) }
        this.timeout = setTimeout(() => {
          this.pushEvent('scroll_top', {})
        }, 700)
      }
    })

    this.handleEvent("scroll-down", () => {
      this.scrollToBottom();
    })

    this.handleEvent("play-message-sound", () => {
      playMessageSound();
    })
  },
  scrollToBottom() {
    requestAnimationFrame(() => {
      this.el.scrollTop = this.el.scrollHeight;
      requestAnimationFrame(() => {
        this.el.scrollTop = this.el.scrollHeight;
      });
    });
  }
};

Hooks.FadeIn = {
  mounted() {
    this.revealNewMessages();
  },
  updated() {
    this.revealNewMessages();
  },
  revealNewMessages() {
    this.el.querySelectorAll('.message-row:not(.message-visible)').forEach((row, index) => {
      row.style.animationDelay = `${Math.min(index * 20, 120)}ms`;
      row.classList.add('message-visible');
    });
  }
};

let csrfToken = document.querySelector("meta[name='csrf-token']").getAttribute("content")
let liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: { _csrf_token: csrfToken },
  hooks: Hooks
})

// Show progress bar on live navigation and form submits
topbar.config({ barColors: { 0: "#29d" }, shadowColor: "rgba(0, 0, 0, .3)" })
window.addEventListener("phx:page-loading-start", _info => topbar.show(300))
window.addEventListener("phx:page-loading-stop", _info => topbar.hide())

// connect if there are any LiveViews on the page
liveSocket.connect()

// expose liveSocket on window for web console debug logs and latency simulation:
// >> liveSocket.enableDebug()
// >> liveSocket.enableLatencySim(1000)  // enabled for duration of browser session
// >> liveSocket.disableLatencySim()
window.liveSocket = liveSocket

