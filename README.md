# Lana Vintage for Code::Blocks

[Инструкция на русском](README.ru.md)

A light C/C++ editor theme recovered from a Code::Blocks 25.03 profile. Dark brown text (#3B2F2A) on warm ivory (#F4ECDD), with muted sepia comments. The original setup used Overpass Mono. The floating Lana companion reacts to builds and runs.

## Install the editor theme on Windows

1. Download the project using **Code → Download ZIP** and extract it.
2. Start Code::Blocks once, then close it. Press **Win + R**, open `%APPDATA%\CodeBlocks` and copy `default.conf` somewhere safe as a backup.
3. Run **cb_share_config.exe** from your Code::Blocks installation folder. On the left (source), open the extracted **theme/lana-vintage.conf**. On the right (destination), open your own **default.conf**.
4. Select **editor → colour_sets → lana_vintage** on the left. Click **Transfer >>>** once, then **Save**.
5. Open Code::Blocks and go to **Settings → Editor → Syntax highlighting**. Select **C/C++** and **Lana Vintage (light)**, then click **OK**. Open a .cpp file to see the colours.
6. Optional: install Overpass Mono from [Google Fonts](https://fonts.google.com/specimen/Overpass+Mono), then select it under **Settings → Editor → General settings → Font**.

To switch back, choose your previous colour theme in Syntax highlighting. To restore the saved profile, close Code::Blocks and replace default.conf with your backup.

## Start the companion

Extract the entire download to a permanent folder. Keep the two launchers, PowerShell script and four PNG files together in the companion folder. The companion uses Windows PowerShell and Windows Forms.

* With Code::Blocks already open, double-click **lana_companion.bat**.
* To open both together, double-click **codeblocks_with_lana.bat**. If your IDE is installed elsewhere, edit the path to codeblocks.exe on the last line of this launcher.

Lana starts in the waiting state. Run a console project from the IDE to see the running reaction. When you close the Code::Blocks runner console, she returns to waiting. Drag the picture to move it. Right-click it to close.

For build reactions, enable HTML build logs in the compiler settings and rebuild. Check that the project produces a file ending in `_build_log.html`. The script searches Desktop and Documents under your Windows profile. If your project is elsewhere (including OneDrive), edit `$ProjectsDir` at the top of lana_companion.ps1, for example `@("D:\Projects")`. A build without a running program shows its result for about three seconds.

ENJOY xoxo

| Waiting | Running / OK | Warning | Error |
| --- | --- | --- | --- |
| ![Waiting](companion/idle.png) | ![Running / OK](companion/ok.png) | ![Warning](companion/warning.png) | ![Error](companion/error.png) |
