# IDM Activation Script
An open-source tool to activate and reset the trial of [Internet Download Manager](https://www.internetdownloadmanager.com/)

## Disclaimer
This repository contains the IDM Activation Script with simplified versions for organizational environments. The original script was created by the community and has been enhanced with additional simplified scripts for environments with restricted security software.

## Features
* IDM freeze trial and activation with registry key lock method
* Activation and trial persist even after installing IDM updates
* IDM trial reset
* Fully open source
* Based on the transparent batch script
* **Simplified versions** for organizational environments with restricted security software

## IAS Latest Release
Last Release - v1.2 (12-Feb-2024)
[GitHub](https://github.com/aqibmehedi007/idm_activator)

## Download / How to use it?
First fresh install [Internet Download Manager](https://www.internetdownloadmanager.com/). Make sure previous cracks/patches are removed/uninstalled if there are any.
After that follow the below steps to activate it.

## Note
* 📌 The activation option is currently not working in the script, use the Freeze trial option to lock the 30-day trial period for the lifetime.

## Method 1 - PowerShell
(Recommended)

* Right-click on the Windows start menu and select PowerShell or Terminal (Not CMD).
* Copy-paste the below code and press enter
*`iex(irm is.gd/idm_reset)`
* You will see the activation options, follow the on-screen instructions.
* That's all.

## Method 2 - Traditional

* Download the file from [GitHub](https://github.com/aqibmehedi007/idm_activator/archive/refs/heads/main.zip)
* Right-click on the downloaded zip file and extract
* In the extracted folder, run the file named `IAS.cmd`
* You will see the activation options, and follow onscreen instructions.
* That's all.

## Method 3 - Simplified Scripts (For Organizational Environments)

For environments with restricted Windows Defender or organizational security policies, use these simplified versions:

### IDM_Reset_Simple.cmd
- **Registry-only approach**: No complex PowerShell operations
- **Minimal footprint**: Removes unnecessary checks and complex logic
- **Backup creation**: Automatically creates registry backups
- **Usage**: Right-click → "Run as administrator"

### IDM_Activate_Simple.cmd
- **Full activation** with fake registration data
- **Generates random** name, email, and serial key
- **Downloads files** via IDM to trigger registry creation
- **Usage**: Right-click → "Run as administrator"

### IDM_Freeze_Simple.cmd (Recommended)
- **Freezes 30-day trial** for lifetime
- **No fake registration** (cleaner approach)
- **Most reliable** option for organizational environments
- **Usage**: Right-click → "Run as administrator"

## Info
### Freeze Trial
* IDM provides a 30-day trial period, you can use this option in the script to lock this trial period for the lifetime so that you won't have to reset the trial again and your trial won't expire.
* This method requires the Internet at the time of applying this option.
* IDM updates can be installed directly without having to freeze it again.

### Activation
(***Currently not working**)

* This script applies the registry lock method to activate the Internet download manager (IDM).
* This method requires the Internet at the time of activation.
* IDM updates can be installed directly without having to activate it again.
* After the activation, if in some cases, IDM starts to show an activation nag screen, then just run the activation option again without using the reset option.

### Reset IDM Activation / Trial
* Internet download manager provides a 30-day trial period, you can use this script to reset this Activation / Trial period whenever you want.
* This option also can be used to restore status if in case IDM reports a fake serial key and other similar errors.

## OS requirement
* The project is supported for Windows 7/8/8.1/10/11 and their Server equivalent.
* The PowerShell method to run IAS is supported on Windows 8 and higher.

## Advanced Info
* To activate in unattended mode, run the script with the /act parameter.
* To freeze the trial in unattended mode, run the script with the /frz parameter.
* To reset in unattended mode, run the script with the /res parameter.

## How does it work?
* IDM stores the data related to trial and activation across various registry keys. Some of these keys are locked to protect them from tampering and data is stored in a pattern to track the fake serial issue and the remaining trial days. To activate it, the script here simply generates those registry keys by triggering a few downloads in IDM, identifies those registry keys, and locks them so IDM can't edit and view them. That way IDM cannot show the warning that it's activated with a fake serial key.

## Registry Keys Modified (Simplified Scripts)

### Deleted Keys:
- `HKCU\Software\DownloadManager\*` (user registration data)
- `HKU\{SID}\Software\DownloadManager\*` (user-specific data)
- `HKLM\Software\Internet Download Manager` (or Wow6432Node variant)

### Added Keys:
- `HKLM\Software\Internet Download Manager\AdvIntDriverEnabled2` = 1

## Backup Files

The scripts create timestamped backup files:
- `_Backup_HKCU_CLSID_{timestamp}.reg`
- `_Backup_HKU-{SID}_CLSID_{timestamp}.reg`

## Troubleshoot
* Browser Integration Fix: [Chrome](https://www.internetdownloadmanager.com/register/new_faq/bi9.html) - [Firefox](https://www.internetdownloadmanager.com/register/new_faq/bi4.html)
* For organizational environments: Use simplified scripts to avoid security software triggers
* Reach out to us on [GitHub Issues](https://github.com/aqibmehedi007/idm_activator/issues) with an error screenshot.

## Differences from Original Script (Simplified Versions)

- **No PowerShell complex operations**: Avoids security software detection
- **No CLSID scanning**: Simplified approach without advanced registry manipulation
- **No internet connectivity checks**: Works offline
- **No color formatting**: Plain text output for compatibility
- **No menu system**: Direct execution

## Security Note

The simplified scripts only modify IDM-related registry entries and do not:
- Download files from internet (except for activation triggers)
- Execute complex PowerShell scripts
- Modify system security settings
- Install or modify any software

## Changelog
### v1.2
* Added back activation option with a randomized name, email, and key in registration details along with a warning that it's not working for some users, the recommended option is to use Freeze trial.
* Added simplified scripts for organizational environments
* Updated repository URL and creator information

### v1.1
* IDM update 6.42b3 has started showing fake serial popups with IAS activation, due to this we have removed the activation option and replaced it with the Freeze trial option to lock the 30-day trial period for the lifetime.
* Now the script will disable quick-edit in CMD windows using Powershell instead of editing the registry, thanks to @abbodi1406 for the code and @awuctl for the idea.
* Code to relaunch script with conhost.exe to avoid terminal app is now merged in quick-edit disable code, thanks to @abbodi1406.
Updated full code from [WindowsAddict ](https://massgrave.dev/idm-activation-script)

### v1.0
* Added the code to relaunch the script with conhost.exe if the script is running from the terminal app.
* Fixed an issue in getting the current user account SID.

### v0.9
* Fixed an issue where the script can not activate and reset IDM in non-admin user accounts.
* Fixed an issue where the script incorrectly shows that IDM is activated.
* Fixed an issue where a fake serial pop-up may appear. The script will also show the info to run the activation option again without using the reset option.
* IDM registry scanning and locking code is now written in Powershell.
* The script update checker code is added to the script.
* The script will now disable quick edit mode temporarily because users often click inside the script window and it pauses the script.
* The script will back up the CLSISD registry keys before performing operations on them.
* Many error checks are added to better identify the issues.

### v0.8
* Move the project to [Github](https://github.com/aqibmehedi007/idm_activator)
* Minor bug fixes
* Add info to inform users that empty registry keys are being deleted when the script deletes a lot of them

## Screenshots
![IAS](https://github.com/aqibmehedi007/idm_activator/assets/screenshots/ias_main.png)

![IAS_Freeze_Trial](https://github.com/aqibmehedi007/idm_activator/assets/screenshots/ias_freeze.png)

## Credits

|                                             |                                                                                                                                                                                                                                        |
|-------------------|-----------------------------------------------------|
| Dukun Cabul                                 | Original researcher of this IDM trial reset and activation logic, made an Autoit tool for these methods, [IDM-AIO_2020_Final](https://nsaneforums.com/topic/371047-discussion-internet-download-manager-fixes/page/8/#comment-1632062) |
| AveYo aka BAU                               | [reg_own lean and mean snippet](https://pastebin.com/XTPt0JSC)                                                                                                                                                                         |
| [abbodi1406](https://github.com/abbodi1406) | Help in coding                                                                                                                                                                                                                         |
| WindowsAddict                               | Original [IAS](https://github.com/WindowsAddict/IDM-Activation-Script) Author                                                                                                                                                                                                                             |
| [aqibmehedi007](https://github.com/aqibmehedi007) | Repository maintainer and simplified script creator - [Website](https://www.aqibmehedi.com)                                                                                                                                                                                                                             |

And thanks to the IDM Activation Script users for their interest, feedback, and assistance.

------------------------------------------------------------------------

Made with Love ❤️