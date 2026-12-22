# How to Completely Remove and Reinstall Microsoft SQL Server (Windows)

Use this if SQL Server is giving errors and you want a clean reinstall. You need administrator rights.

> **Warning:** This can permanently remove your databases. Back them up first. Do not do this on a shared, college or work server without permission.

## 1. Back up your data
Back up your databases to a folder outside SQL Server's folders. If backup fails, stop the SQL Server services (step 2) and copy your `.mdf` and `.ldf` files.

## 2. Stop services
Press **Win + R**, type `services.msc`, and stop every service with **SQL Server** in its name.

## 3. Uninstall
1. Open **Control Panel > Programs and Features**.
2. Select **Microsoft SQL Server (your version) > Uninstall/Change > Remove**.
3. Select your instance and all its features.
4. Uninstall SQL Server Management Studio, Browser, VSS Writer and Setup files.
5. Remove SQL ODBC/OLE DB drivers only if no other app needs them.
6. Restart.

## 4. Delete leftover folders (if present)
- `C:\Program Files\Microsoft SQL Server`
- `C:\Program Files (x86)\Microsoft SQL Server`
- `C:\ProgramData\Microsoft\Microsoft SQL Server`
- `%AppData%\Microsoft\SQL Server Management Studio`

## 5. Delete leftover services
Open **Command Prompt as administrator**. Run only the block for your setup.

**Default instance**
```bat
sc delete MSSQLSERVER
sc delete SQLSERVERAGENT
sc delete SQLTELEMETRY
```

**Named instance** (replace `SQLEXPRESS` with your instance name)
```bat
sc delete "MSSQL$SQLEXPRESS"
sc delete "MSSQL$SQLEXPRESS01" (if multiple named instanced was installed)
sc delete "SQLAgent$SQLEXPRESS"
sc delete "SQLAgent$SQLEXPRESS01" (if multiple instanced was installed).
sc delete "SQLTELEMETRY$SQLEXPRESS"
```

**Shared services** (only if no other SQL instance remains)
```bat
sc delete SQLBrowser
sc delete SQLWriter
```

`SQLTELEMETRY` is the **CEIP** service.

## 6. Clean the registry (only if reinstall still fails)
Open `regedit`, back up with **File > Export**, then delete:
- `HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Microsoft SQL Server`
- `HKEY_LOCAL_MACHINE\SOFTWARE\WOW6432Node\Microsoft\Microsoft SQL Server`

## 7. Reinstall
Restart, then run the SQL Server installer as administrator.

## Common messages
| Message | What to do |
|---|---|
| Service does not exist | It is already removed, or the name differs. Check **Service name** in `services.msc`. |
| Marked for deletion | Close the Services window and restart. |
| Access is denied | Run Command Prompt as administrator. |
