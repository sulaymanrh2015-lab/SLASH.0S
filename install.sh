#!/data/data/com.termux/files/usr/bin/bash
pkg update -y && pkg install proot-distro x11-repo pulseaudio -y
pkg install termux-x11-nightly -y
proot-distro install debian
proot-distro login debian -- bash -c "apt update && apt install xfce4 xfce4-goodies dbus-x11 chromium sudo python3 python3-pygame python3-gi gir1.2-gtk-3.0 arc-theme onboard wmctrl wine wine64 -y && useradd -m -s /bin/bash -G sudo myos && useradd -m -s /bin/bash -G sudo TEST"
proot-distro login debian -- bash -c 'cat << "E1" > /usr/local/bin/myboot.py
import pygame, sys, time

pygame.init()
screen = pygame.display.set_mode((0, 0), pygame.FULLSCREEN)
w, h = screen.get_size()
pygame.mouse.set_visible(False)

font_slash = pygame.font.SysFont("monospace", int(h * 0.14), bold=True)
font_bar = pygame.font.SysFont("monospace", int(h * 0.03), bold=True)

spinner = ["|", "/", "-", "\\"]
bar_length = 24

for progress in range(0, 101):
    for event in pygame.event.get():
        if event.type == pygame.QUIT:
            sys.exit()
    screen.fill((0, 0, 0))
    spin_char = spinner[progress % len(spinner)]
    slash_surf = font_slash.render(spin_char, True, (0, 255, 170))
    screen.blit(slash_surf, (w // 2 - slash_surf.get_width() // 2, int(h * 0.36)))

    filled = int(bar_length * (progress / 100))
    bar_text = "[" + ("#" * filled) + ("." * (bar_length - filled)) + "] " + str(progress) + "%"
    bar_surf = font_bar.render(bar_text, True, (0, 255, 170))
    screen.blit(bar_surf, (w // 2 - bar_surf.get_width() // 2, int(h * 0.56)))

    pygame.display.flip()
    time.sleep(0.035)

time.sleep(0.3)
pygame.quit()

E1
cat << "E2" > /usr/local/bin/slash_login.py
import gi, sys, os, json
gi.require_version("Gtk", "3.0")
from gi.repository import Gtk, Gdk

PIN_FILE = "/etc/slash_pins.json"
RECOVERY_KEY = "0000"

def load_pins():
    if os.path.exists(PIN_FILE):
        try:
            with open(PIN_FILE, "r") as f:
                return json.load(f)
        except Exception:
            pass
    return {"TEST": "2015", "MYOS": "2015"}

def save_pins(data):
    with open(PIN_FILE, "w") as f:
        json.dump(data, f)

ACCOUNTS = load_pins()

CSS = b"""
window { background-color: #05080e; color: #e6f1ff; font-family: monospace; }
#login_card { background-color: #0e131d; border: 2px solid #00ffaa; border-radius: 18px; padding: 20px; }
#logo_lbl { font-size: 34px; font-weight: bold; color: #00ffaa; }
.acct_btn { background: rgba(255, 255, 255, 0.08); color: #e6f1ff; font-size: 15px; font-weight: bold; border-radius: 10px; padding: 10px 16px; border: 1px solid rgba(0, 255, 170, 0.3); }
.acct_active { background: #00ffaa; color: #05080e; font-size: 15px; font-weight: bold; border-radius: 10px; padding: 10px 16px; border: none; }
#pin_entry { background: #05080e; color: #00ffaa; font-size: 24px; border: 2px solid #00ffaa; border-radius: 10px; padding: 10px; }
.num_btn { background: rgba(255, 255, 255, 0.08); color: #e6f1ff; font-size: 22px; font-weight: bold; border-radius: 12px; padding: 12px 20px; border: 1px solid rgba(0, 255, 170, 0.3); }
#unlock_btn { background: #00ffaa; color: #05080e; font-size: 18px; font-weight: bold; border-radius: 12px; padding: 13px; border: none; }
#reset_btn { background: transparent; color: #88aaff; font-size: 14px; font-weight: bold; border-radius: 8px; padding: 8px; border: 1px solid rgba(136, 170, 255, 0.4); }
#err_lbl { color: #ff5566; font-size: 14px; font-weight: bold; }
"""

class LoginScreen(Gtk.Window):
    def __init__(self):
        super().__init__()
        self.set_decorated(False)
        self.fullscreen()
        self.set_keep_above(True)
        self.selected = "TEST"
        self.mode = "LOGIN"
        self.acct_btns = {}

        outer = Gtk.Box(orientation=Gtk.Orientation.VERTICAL)
        outer.set_valign(Gtk.Align.CENTER)
        outer.set_halign(Gtk.Align.CENTER)
        self.add(outer)

        card = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
        card.set_name("login_card")
        outer.pack_start(card, False, False, 0)

        logo = Gtk.Label(label="/ SLASH.OS")
        logo.set_name("logo_lbl")
        card.pack_start(logo, False, False, 0)

        acct_row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        acct_row.set_halign(Gtk.Align.CENTER)
        for name in ACCOUNTS:
            b = Gtk.Button(label="USER: " + name)
            b.connect("clicked", self.pick_account, name)
            self.acct_btns[name] = b
            acct_row.pack_start(b, False, False, 0)
        card.pack_start(acct_row, False, False, 2)
        self.refresh_account_styles()

        self.entry = Gtk.Entry()
        self.entry.set_name("pin_entry")
        self.entry.set_visibility(True)
        self.entry.set_alignment(0.5)
        self.entry.set_placeholder_text("ENTER PIN")
        self.entry.connect("activate", self.on_submit)
        card.pack_start(self.entry, False, False, 2)

        self.err = Gtk.Label(label="")
        self.err.set_name("err_lbl")
        card.pack_start(self.err, False, False, 0)

        grid = Gtk.Grid(row_spacing=8, column_spacing=8)
        grid.set_halign(Gtk.Align.CENTER)
        keys = [
            ("1", 0, 0), ("2", 1, 0), ("3", 2, 0),
            ("4", 0, 1), ("5", 1, 1), ("6", 2, 1),
            ("7", 0, 2), ("8", 1, 2), ("9", 2, 2),
            ("CLR", 0, 3), ("0", 1, 3), ("DEL", 2, 3),
        ]
        for txt, c, r in keys:
            b = Gtk.Button(label=txt)
            b.get_style_context().add_class("num_btn")
            b.connect("clicked", self.on_key, txt)
            grid.attach(b, c, r, 1, 1)
        card.pack_start(grid, False, False, 2)

        self.action_btn = Gtk.Button(label="UNLOCK SLASH.OS")
        self.action_btn.set_name("unlock_btn")
        self.action_btn.connect("clicked", self.on_submit)
        card.pack_start(self.action_btn, False, False, 2)

        self.reset_btn = Gtk.Button(label="FORGOT / CHANGE PIN")
        self.reset_btn.set_name("reset_btn")
        self.reset_btn.connect("clicked", self.toggle_reset_mode)
        card.pack_start(self.reset_btn, False, False, 0)

        self.show_all()

    def pick_account(self, w, name):
        self.selected = name
        self.mode = "LOGIN"
        self.entry.set_text("")
        self.entry.set_placeholder_text("ENTER PIN")
        self.action_btn.set_label("UNLOCK SLASH.OS")
        self.reset_btn.set_label("FORGOT / CHANGE PIN")
        self.err.set_text("")
        self.refresh_account_styles()

    def refresh_account_styles(self):
        for name, b in self.acct_btns.items():
            ctx = b.get_style_context()
            ctx.remove_class("acct_btn")
            ctx.remove_class("acct_active")
            ctx.add_class("acct_active" if name == self.selected else "acct_btn")

    def toggle_reset_mode(self, w):
        self.entry.set_text("")
        if self.mode == "LOGIN":
            self.mode = "VERIFY_RECOVERY"
            self.err.set_text("ENTER MASTER CODE (0000)")
            self.entry.set_placeholder_text("MASTER CODE")
            self.action_btn.set_label("VERIFY CODE")
            self.reset_btn.set_label("CANCEL")
        else:
            self.pick_account(None, self.selected)

    def on_key(self, w, txt):
        cur = self.entry.get_text()
        if txt == "CLR":
            self.entry.set_text("")
        elif txt == "DEL":
            self.entry.set_text(cur[:-1])
        else:
            self.entry.set_text(cur + txt)

    def on_submit(self, w):
        val = self.entry.get_text()
        if self.mode == "LOGIN":
            if val == ACCOUNTS.get(self.selected):
                with open("/tmp/slash_user", "w") as f:
                    f.write("TEST" if self.selected == "TEST" else "myos")
                Gtk.main_quit()
            else:
                self.err.set_text("WRONG PIN FOR " + self.selected)
                self.entry.set_text("")
        elif self.mode == "VERIFY_RECOVERY":
            if val == RECOVERY_KEY:
                self.mode = "SET_NEW_PIN"
                self.entry.set_text("")
                self.entry.set_placeholder_text("TYPE NEW PIN")
                self.err.set_text("SET NEW PIN FOR " + self.selected)
                self.action_btn.set_label("SAVE NEW PIN")
            else:
                self.err.set_text("INVALID MASTER CODE")
                self.entry.set_text("")
        elif self.mode == "SET_NEW_PIN":
            if len(val) >= 4:
                ACCOUNTS[self.selected] = val
                save_pins(ACCOUNTS)
                self.pick_account(None, self.selected)
                self.err.set_text("PIN UPDATED! ENTER NEW PIN")
            else:
                self.err.set_text("PIN MUST BE AT LEAST 4 DIGITS")

p = Gtk.CssProvider()
p.load_from_data(CSS)
Gtk.StyleContext.add_provider_for_screen(Gdk.Screen.get_default(), p, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION)
LoginScreen()
Gtk.main()

E2
cat << "E3" > /usr/local/bin/slash_ui.py
import gi, subprocess, datetime, os
gi.require_version("Gtk", "3.0")
from gi.repository import Gtk, Gdk, GLib

CSS = b"""
window { background-color: rgba(10, 14, 20, 0.97); color: #e6f1ff; font-family: monospace; }
#home_btn { background: #00ffaa; color: #05080e; font-weight: bold; font-size: 26px; border-radius: 12px; padding: 4px 20px; border: none; }
.bar_btn { background: rgba(255, 255, 255, 0.08); color: #e6f1ff; font-weight: bold; font-size: 15px; border-radius: 10px; padding: 6px 14px; border: 1px solid rgba(0, 255, 170, 0.3); }
#menu_box { background-color: #0e131d; border: 2px solid #00ffaa; border-radius: 16px; padding: 16px; }
.menu_item { background: rgba(255, 255, 255, 0.04); color: #e6f1ff; font-size: 18px; padding: 14px 18px; border-radius: 10px; border: none; }
#shutdown_btn { background: rgba(255, 65, 85, 0.22); color: #ff5566; font-weight: bold; font-size: 18px; padding: 14px 18px; border-radius: 10px; border: 1px solid #ff5566; }
#clock_lbl { font-size: 16px; font-weight: bold; color: #00ffaa; padding-right: 10px; }
"""

class StartMenu(Gtk.Window):
    def __init__(self, bar_h):
        super().__init__(type=Gtk.WindowType.POPUP)
        self.set_decorated(False)
        self.set_keep_above(True)
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
        box.set_name("menu_box")
        self.add(box)
        hdr = Gtk.Label(label="  /  SLASH.OS")
        hdr.set_xalign(0)
        box.pack_start(hdr, False, False, 4)
        apps = [
            (">_  Terminal", "xfce4-terminal --maximize"),
            ("[]  Files", "thunar"),
            ("()  Browser", "chromium --no-sandbox"),
            ("**  Settings", "xfce4-settings-manager"),
            ("++  Display & DPI", "xfce4-display-settings"),
        ]
        for label, cmd in apps:
            b = Gtk.Button(label=label)
            b.get_style_context().add_class("menu_item")
            b.get_child().set_xalign(0)
            b.connect("clicked", self.run_app, cmd)
            box.pack_start(b, False, False, 0)
        sd = Gtk.Button(label="[X]  Shut Down SLASH.OS")
        sd.set_name("shutdown_btn")
        sd.connect("clicked", lambda w: subprocess.Popen("xfce4-session-logout --logout || killall -9 xfce4-session", shell=True))
        box.pack_start(sd, False, False, 6)
        self.show_all()
        self.hide()
        sh = Gdk.Screen.get_default().get_height()
        _, nat = self.get_preferred_size()
        self.move(12, sh - bar_h - nat.height - 12)

    def run_app(self, w, cmd):
        self.hide()
        subprocess.Popen(cmd, shell=True)

class BottomBar(Gtk.Window):
    def __init__(self):
        super().__init__()
        self.set_decorated(False)
        self.set_keep_above(True)
        self.set_skip_taskbar_hint(True)
        self.set_type_hint(Gdk.WindowTypeHint.DOCK)
        scr = Gdk.Screen.get_default()
        sw, sh, bh = scr.get_width(), scr.get_height(), 64
        self.resize(sw, bh)
        self.move(0, sh - bh)
        self.menu = StartMenu(bh)
        hbox = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        hbox.set_margin_start(10); hbox.set_margin_end(10); hbox.set_margin_top(8); hbox.set_margin_bottom(8)
        self.add(hbox)
        btn = Gtk.Button(label="/")
        btn.set_name("home_btn")
        btn.connect("clicked", lambda w: self.menu.hide() if self.menu.get_visible() else self.menu.show_all())
        hbox.pack_start(btn, False, False, 0)
        kb = Gtk.Button(label="KB")
        kb.get_style_context().add_class("bar_btn")
        kb.connect("clicked", lambda w: subprocess.Popen("pgrep onboard && pkill onboard || onboard &", shell=True))
        hbox.pack_start(kb, False, False, 0)
        nxt = Gtk.Button(label="SWITCH")
        nxt.get_style_context().add_class("bar_btn")
        nxt.connect("clicked", lambda w: subprocess.Popen("wmctrl -l | awk 'NR==1{print $1}' | xargs -r wmctrl -i -a", shell=True))
        hbox.pack_start(nxt, False, False, 0)
        self.clk = Gtk.Label()
        self.clk.set_name("clock_lbl")
        hbox.pack_end(self.clk, False, False, 0)
        self.tick()
        GLib.timeout_add_seconds(1, self.tick)
        self.show_all()

    def tick(self):
        self.clk.set_text(datetime.datetime.now().strftime("%H:%M"))
        return True

p = Gtk.CssProvider()
p.load_from_data(CSS)
Gtk.StyleContext.add_provider_for_screen(Gdk.Screen.get_default(), p, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION)
BottomBar()
Gtk.main()

E3
chmod +x /usr/local/bin/myboot.py /usr/local/bin/slash_login.py /usr/local/bin/slash_ui.py
for U in myos TEST; do mkdir -p /home/$U/.config/autostart; printf "[Desktop Entry]\nType=Application\nName=SlashUI\nExec=python3 /usr/local/bin/slash_ui.py\n" > /home/$U/.config/autostart/slash-ui.desktop; chown -R $U:$U /home/$U; done'
cat << "E4" > ~/start-myos.sh
#!/data/data/com.termux/files/usr/bin/bash
termux-wake-lock
pkill -9 -f com.termux.x11 2>/dev/null
rm -rf $TMPDIR/.X11-unix $TMPDIR/.X0-lock $TMPDIR/slash_user 2>/dev/null
export XDG_RUNTIME_DIR=${TMPDIR}
termux-x11 :0 >/dev/null 2>&1 &
sleep 3
am start --user 0 -n com.termux.x11/.MainActivity >/dev/null 2>&1
proot-distro login debian --shared-tmp -- bash -c "export DISPLAY=:0; python3 /usr/local/bin/myboot.py; python3 /usr/local/bin/slash_login.py"
CHOSEN=$(cat $TMPDIR/slash_user 2>/dev/null | tr -d '[:space:]')
[ -z "$CHOSEN" ] && CHOSEN="myos"
proot-distro login debian --user "$CHOSEN" --shared-tmp --bind /sdcard/Download:/home/"$CHOSEN"/Downloads -- bash -c "mkdir -p /tmp/rt-$CHOSEN && chmod 700 /tmp/rt-$CHOSEN; export DISPLAY=:0 XDG_RUNTIME_DIR=/tmp/rt-$CHOSEN; dbus-launch --exit-with-session startxfce4"

E4
chmod +x ~/start-myos.sh && cp ~/start-myos.sh $PREFIX/bin/slash
echo "SLASH.OS INSTALLED! Type slash to boot."
