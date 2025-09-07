# File Modifier Watcher for KeepPassXC

The script checks if any changes has been made for the password database file (.kdbx) for KeepassXC and uses `rclone` to sync the file with Google Drive. The script is available in two versions: `file_modifier_watcher.ps1` for PowerShell on Windows and `file_modifier_watcher.sh` for Linux. The goal of this script was to be run unattended to constantly check for updates in the background on my Windows 10 machine and my samsung s21 phone with termux.

## Functionality

The file modifier watcher performs the following tasks:

1. Syncs the file with a Google Drive and specific path using `rclone`.
2. Checks if the local file is more up to date than the cloud either by comparing the modification time within a time window or by checking for the presence of a file called `CheckCloud.txt` in the same directory as script.
3. If the local file is not up to date, it downloads the latest version from the cloud using `rclone`.

## Getting Started

To set up this script on your system, follow these steps:

1. Install `termux` on your Android device. More information can be found [here](https://wiki.termux.com/wiki/Remote_Access).

2. Update `termux` before installing the required packages. Instructions can be found [here](https://joeprevite.com/ssh-termux-from-computer/).

3. Generate SSH keys by running `ssh-keygen -A`. Ensure that `sshd` is running properly on your device.

4. Create a separate file to execute the bash script, as the phone is not rooted. Name the file `.run_file_modifier.sh` and make it executable.

5. Configure `termux` as per your requirements. Details can be found [here](https://www.rajashekar.org/configure-termux/).

6. Install `termux-boot` from F-Droid to enable the script to run on boot.

7. Copy the file `start-run_file_modifier` from the path `/data/data/com.termux/files/home/.termux/boot/` on your device to a desired location using `scp`. This file is responsible for executing `.run_file_modifier.sh`.

## Usage
One windows, you can run the script in a powershell console as such:
```
PS C:\Users\kyrlon\Password_db_sync> .\file_modifier_watcher.ps1
```
or in command prompt
```
C:\> PowerShell.exe -command "C:\Users\Password_db_sync\file_modifier_watcher.ps1"
```

On Linux, the script can be run (make sure it is executable with `chmod +x`):
```
./file_modifier_watcher.sh
```

or simply calling bash (or preference of shell):

```
bash file_modifier_watcher.sh
```


Once the above steps are completed and the script is set up, the file modifier watcher will automatically sync and check for changes in the local file according to the defined conditions. If necessary, it will download the latest version from the cloud.

