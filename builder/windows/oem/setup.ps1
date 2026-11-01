# First boot: SSH access by key, no sleep, and no real-time scanning of the build folder.
Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0 -ErrorAction SilentlyContinue
Set-Service sshd -StartupType Automatic
Start-Service sshd
New-NetFirewallRule -Name sshd-builder -DisplayName "OpenSSH Server" -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22 -ErrorAction SilentlyContinue
New-ItemProperty -Path "HKLM:\SOFTWARE\OpenSSH" -Name DefaultShell -Value "C:\Windows\System32\cmd.exe" -PropertyType String -Force
Copy-Item C:\OEM\authorized_keys C:\ProgramData\ssh\administrators_authorized_keys -Force
icacls C:\ProgramData\ssh\administrators_authorized_keys /inheritance:r /grant "Administrators:F" /grant "SYSTEM:F"
powercfg /change standby-timeout-ac 0
powercfg /change monitor-timeout-ac 0
New-Item -ItemType Directory -Force C:\build
Add-MpPreference -ExclusionPath C:\build -ErrorAction SilentlyContinue
Set-TimeZone -Id UTC # The VM clock reads the host RTC as local time, which is UTC here
