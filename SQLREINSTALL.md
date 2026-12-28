# SQL Server 2025 Reinstall Guide (Windows 11)

## The problem
SQL files and services were deleted by hand. Windows kept the old installer and registry records, so setup failed or chose names like `SQLEXPRESS02`.

**Rule:** uninstall SQL Server from **Settings > Installed apps** first. Don't delete its folders, services or registry keys by hand.

## 1. Before you start
- Back up `.mdf` and `.ldf` database files.
- Create a restore point and export any registry key before editing it.

## 2. Normal uninstall
In Settings, remove **SQL Server 2025 (64-bit)** first (all instances), then Browser and VSS Writer, and **Setup (English)** last. Restart.

## 3. If normal uninstall fails: remove leftover packages
Run in **PowerShell (Administrator)**. This removes **every SQL Server 2025 package**, so use it only if you want all of them gone.

```powershell
Checkpoint-Computer -Description "Before SQL removal"
New-Item -ItemType Directory D:\sqlremove -Force | Out-Null

$rank = { switch -Regex ($_.DisplayName) {
  "Database Engine Services" {1} "RsFx" {2} "Database Engine Shared" {3}
  "VSS Writer" {5} "Setup \(English\)" {6} default {4} } }

$apps = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*","HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*" -ErrorAction SilentlyContinue |
  Where-Object { $_.DisplayName -match "SQL Server 2025" -and $_.PSChildName -like "{*}" } |
  Sort-Object $rank

$results = foreach ($a in $apps) {
  $id = $a.PSChildName
  $p = Start-Process msiexec.exe -ArgumentList "/x $id /qn /norestart /l*v D:\sqlremove\$id.log" -Wait -PassThru
  [pscustomobject]@{ Name = $a.DisplayName; ID = $id; Code = $p.ExitCode }
}
$results | Format-Table -AutoSize | Out-String -Width 200 | Set-Content D:\sqlremove\results.txt
notepad D:\sqlremove\results.txt
```

Codes: `0`/`3010` removed, `1605` already gone, anything else failed. A few failed engine packages did not stop the reinstall in this case. Restart afterwards.

## 4. Install
Run `C:\SQL2025\ExpressAdv_ENU\setup.exe` as Administrator.

1. **New SQL Server standalone installation**
2. Untick **Azure Extension**
3. Features: **Database Engine Services** only
4. Instance: **Named instance** `SQLDEV` (a fresh name avoids old clashes)
5. Authentication: **Mixed Mode**, set a strong `sa` password, **Add Current User**

## 5. If VSS Writer fails to start
```powershell
$msi = Get-ChildItem C:\SQL2025\ExpressAdv_ENU -Recurse -Filter SqlWriter.msi | Where-Object FullName -match "x64" | Select-Object -First 1
Start-Process msiexec.exe -ArgumentList "/i `"$($msi.FullName)`"" -Wait
Start-Service SQLWriter
Get-Service SQLWriter
```
Then run `setup.exe` > **Maintenance > Repair** > `SQLDEV`.

## 6. Connect (SSMS)
- Server name: `.\SQLDEV`
- Authentication: Windows Authentication
- Tick **Trust server certificate**

```sql
SELECT @@VERSION;
SELECT @@SERVERNAME, IS_SRVROLEMEMBER('sysadmin');  -- 1 = admin
```

## 7. Troubleshooting logs
`C:\Program Files\Microsoft SQL Server\170\Setup Bootstrap\Log\`
- `Summary.txt`: what failed
- `<date_time>\Detail.txt`: why it failed

SQL Server's own log: `C:\Program Files\Microsoft SQL Server\MSSQL17.SQLDEV\MSSQL\Log\ERRORLOG`
