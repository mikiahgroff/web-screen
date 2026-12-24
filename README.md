# web-screen

Turns a mini PC into a screen that shows one web page, full screen, and nothing else. It starts by itself when the power comes on. You can change the page from your own computer, and viewers never see a mouse or a desktop.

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


## How it works

At startup, systemd (part of Debian) runs `start-screen`, which opens the address saved in `/etc/screen/url` in Chromium. [Cage](https://github.com/cage-kiosk/cage) keeps it full screen with no desktop. `set-url` saves a new address and restarts it.
