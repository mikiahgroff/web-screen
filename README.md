# web-screen

Turns a mini PC into a screen that shows a web page, full screen, and nothing else. Plug in more than one monitor and each can show its own page. It starts by itself when the power comes on. You can change the page from your own computer, and viewers never see a mouse or a desktop.

## Set up a screen

You need a 64-bit Intel or AMD mini PC with internet, plus a keyboard and a USB stick for setup.

**1. Install Debian 13.** 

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

## More than one monitor

Every monitor shows the main page until you give it its own. A monitor is named after the port it's plugged into, such as `HDMI-A-1` or `DP-1`, so you can swap a monitor and the page stays.

| Do this | Command |
|---|---|
| Show each monitor's name on it for 20 seconds | `ssh alex@192.168.1.50 identify` |
| List the monitors and their pages | `ssh alex@192.168.1.50 screens` |
| Give one monitor its own page | `ssh alex@192.168.1.50 "set-url DP-1 'https://example.com/page?a=1&b=2'"` |
| Put it back on the main page | `ssh alex@192.168.1.50 set-url DP-1 main` |
| Restart one monitor's page | `ssh alex@192.168.1.50 restart-screen DP-1` |
| Get a picture of one monitor | `ssh alex@192.168.1.50 screenshot DP-1 > screen1.png` |

`set-url` without a name changes the main page. Each monitor has its own sign-ins, and they stay with the port too.

## Update

Run the install command from step 2 again on the mini PC. It keeps your pages and sign-ins, then restarts.

## How it works

At startup, systemd (part of Debian) runs `start-screen`, which starts [Sway](https://swaywm.org) with no desktop or shortcuts. `run-pages` then keeps one full-screen Chromium open on each monitor. The main page is saved in `/etc/screen/url`, and a monitor's own page in a file such as `/etc/screen/DP-1.url`. `set-url` saves a new address and reopens only the pages that changed.
