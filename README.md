# web-screen

Turns a mini PC into a screen that shows one web page, full screen, and nothing else. It starts by itself when the power comes on. You can change the page from your own computer, and viewers never see a mouse or a desktop.

## Set up a screen

You need a 64-bit Intel or AMD mini PC with internet, plus a keyboard and a USB stick for setup.

**1. Install Debian 13.** Download it from [debian.org](https://www.debian.org/download), write it to the USB stick with [balenaEtcher](https://etcher.balena.io), and start the mini PC from the stick. The default answers are fine all the way through. This erases the mini PC.

**2. Log in, open Terminal, and run this:**

```
bash -c "$(wget -nv -O- https://raw.githubusercontent.com/mikiahgroff/web-screen/main/install.sh)"
```

It asks for the web address to show and your password. Then it installs everything and restarts into your page.

**Before it restarts, write down the `ssh` line it prints.** You'll use it to change the page. Then unplug the keyboard and mouse.

## Change the page

Use Terminal (Mac or Linux) or PowerShell (Windows) on your own computer. Replace `alex@192.168.1.50` with what your `ssh` line showed.

| Do this | Command |
|---|---|
| Change the page | `ssh alex@192.168.1.50 "set-url 'https://example.com/page?a=1&b=2'"` |
| See which page is set | `ssh alex@192.168.1.50 set-url` |
| Restart a stuck page | `ssh alex@192.168.1.50 restart-screen` |
| Get a picture of the screen | `ssh alex@192.168.1.50 screenshot > screen1.png` |

- **Keep both sets of quotes when you change the page.** Without them, everything after the first `&` is lost.
- On Windows, take pictures from Command Prompt. Older PowerShell versions damage the file.
- If your page needs a private sign-in link first, set that link, wait for it to load, then set the normal page.

## Reach it from anywhere (optional)

Those commands work on the same network. To connect from somewhere else, install [Tailscale](https://tailscale.com) on your computer, then connect to the mini PC and run:

```
curl -fsSL https://tailscale.com/install.sh | sh
sudo tailscale up
```

Open the link it prints and sign in with the same account. Then use the mini PC's Tailscale name in place of the number. If `sudo` says you aren't allowed, run `su -` first and leave `sudo` off.

## If something goes wrong

| What you see | What to do |
|---|---|
| Doesn't turn on after a power cut | In the BIOS, turn on "Restore on AC Power Loss" or similar |
| Black for up to a minute at startup | It's waiting for the network, and then opens anyway |
| Still black | Press Ctrl+Alt+F2, log in, and run `journalctl -u screen -b` with `sudo`, or after `su -` |
| The number stopped working | The router gave it a new one. Press Ctrl+Alt+F2, log in, and run `hostname -I` |

You can run the install command again at any time.

## How it works

At startup, systemd (part of Debian) runs `start-screen`, which opens the address saved in `/etc/screen/url` in Chromium. [Cage](https://github.com/cage-kiosk/cage) keeps it full screen with no desktop. `set-url` saves a new address and restarts it.
