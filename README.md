# web-screen

Turns a mini PC into a screen that shows one web page, full screen, and nothing else. It starts by itself when the power comes on. You can change the page from your own computer without anything moving around on the screen.

You don't need to know git or Linux. Allow about an hour for the first one.

## What you need

- A 64-bit Intel or AMD mini PC, and a screen
- A keyboard and a USB stick, for setup only
- A network cable or Wi-Fi
- Your own computer (Windows, Mac or Linux) on the same network

**Setup erases everything on the mini PC.**

## Step 1: Put Debian on the mini PC

Debian is the free operating system this runs on. Version 13 is the best choice, and 12 works too.

1. On your own computer, download the 64-bit PC installer from [debian.org](https://www.debian.org/download).
2. Write it to the USB stick with [balenaEtcher](https://etcher.balena.io).
3. Plug the stick into the mini PC, turn it on and choose the USB stick. The key for the boot menu is often F7, F10, F11 or F12.
4. Follow the installer. Three answers matter:
   - **Hostname:** a name for this screen, such as `screen1`.
   - **Root password:** leave it **blank**. Then make your own user, such as `alex`, with a password you'll remember.
   - **Software selection:** untick **Debian desktop environment** and **GNOME**. Tick **SSH server** and **standard system utilities**.
5. Remove the USB stick when it restarts. You'll see a black screen with a login prompt. That's correct.

## Step 2: Find the mini PC's address

On the mini PC, log in with the user you made, then type:

```
hostname -I
```

Write down the first number, such as `192.168.1.50`. In the steps below, replace `alex` with your user and `192.168.1.50` with your number.

## Step 3: Download this project

On your own computer, at the top of this GitHub page:

1. Click the green **Code** button.
2. Click **Download ZIP**.
3. Unzip it. You'll get a folder called `web-screen-main`. If there's another `web-screen-main` folder inside it, use the inner one.

If the project is private, sign in to GitHub first.

## Step 4: Copy it to the mini PC

Open **Terminal** (Mac or Linux) or **PowerShell** (Windows). Type this with a space at the end, but don't press Enter yet:

```
scp -r 
```

Drag the `web-screen-main` folder into the window, which fills in where it is. Then add a space and the rest, so it looks like this:

```
scp -r /Users/alex/Downloads/web-screen-main alex@192.168.1.50:
```

Keep the colon at the end. Press Enter, type `yes` if asked, then your mini PC password. Nothing shows while you type a password. That's normal.

## Step 5: Install

Connect to the mini PC:

```
ssh alex@192.168.1.50
```

Then run these one at a time, with your own web address between the quotes:

```
cd web-screen-main
sudo bash install.sh 'https://example.com/page?a=1&b=2'
sudo reboot
```

The installer downloads everything it needs. After the restart, your page should fill the screen. Unplug the keyboard and any mouse, because a pointer can show if a mouse is connected.

## Everyday use

Run these from Terminal or PowerShell on your own computer.

**Change the page:**

```
ssh alex@192.168.1.50 "set-url 'https://example.com/page?a=1&b=2'"
```

Keep both sets of quotes. Without them, everything after the first `&` is lost. It prints the address it saved, so check that it's right.

**See which page is set:**

```
ssh alex@192.168.1.50 set-url
```

**Restart the page if it's stuck:**

```
ssh alex@192.168.1.50 restart-screen
```

**Get a picture of what's showing.** On Windows, run this one in Command Prompt, because older PowerShell versions damage the picture:

```
ssh alex@192.168.1.50 screenshot > screen1.png
```

**If your page needs a private sign-in link first:** use `set-url` with that link, wait for it to load, then use `set-url` with the normal page.

## Reach it from anywhere (optional)

The steps above work on the same network. To connect from somewhere else, use [Tailscale](https://tailscale.com), a private network between your own devices.

1. Install Tailscale on your own computer and sign in.
2. Connect to the mini PC and run:

   ```
   curl -fsSL https://tailscale.com/install.sh | sh
   sudo tailscale up
   ```

3. Open the link it prints and sign in with the same account.
4. Use the mini PC's Tailscale name in place of the number, such as `alex@screen1`.

## More than one screen

Repeat the steps on each mini PC, with a different hostname each time.

## If something goes wrong

| What you see | What to do |
|---|---|
| Doesn't turn on after a power cut | In the mini PC's BIOS, set it to power on when power returns. The setting is often called "Restore on AC Power Loss" |
| Black screen for up to a minute at startup | It's waiting for the network. It then opens anyway |
| Still black | Connect with `ssh` and run `sudo journalctl -u screen -b`, which shows the error |
| The number stopped working | The router gave it a new one. Repeat step 2, or use Tailscale. For step 2, press Ctrl+Alt+F2 to get a login prompt |
| "This needs Debian 12 or 13" | Another system is installed. Go back to step 1 |
| "A desktop is installed" | Reinstall Debian with the desktop unticked |

It's safe to run `install.sh` again at any time.

## How it works

At startup, systemd (part of Debian) runs `start-screen`. That reads the address saved in `/etc/screen/url` and opens it in Chromium, inside [Cage](https://github.com/cage-kiosk/cage), which shows one app full screen. `set-url` saves a new address and restarts it.
