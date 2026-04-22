$filename = "E:\Documents\Passwords.kdbx"
$timestampfile = "$PSScriptRoot\timestamp.txt"
$logfile = "$PSScriptRoot\rclone_log.txt"

# Interval to check cloud version (in minutes)
$cloudCheckIntervalMinutes = 5
$lastCloudCheckTime = (Get-Date).AddMinutes(-$cloudCheckIntervalMinutes) # Trigger check immediately on startup
$checkCloudFile = "$PSScriptRoot\CheckCloud.txt"

Function Compare-ModTime {
    #Checks if the cloud version is more recent or not

    $cloudFile = "remote_gdrive:Passwords.kdbx"

    #notsure why the json content is in the middle array
    $cloudModTime = [DateTime]((rclone lsjson -M $cloudFile)[1] | ConvertFrom-Json | Select-Object -ExpandProperty ModTime) 
    $localModTime = [DateTime]((rclone lsjson -M $filename)[1] | ConvertFrom-Json | Select-Object -ExpandProperty ModTime)

    if ($cloudModTime -gt $localModTime) {
        Write-Host "$cloudFile is newer than $filename. Downloading cloud version..."
        $file_path = [System.IO.Path]::GetDirectoryName("$filename")
        rclone copyto $cloudFile $filename --log-file $logfile --log-level INFO
    }
    
}
# Infinite loop
while ($true) {
  
    #check if the Password file exists, if not download from cloud...
    if (-not (Test-Path $filename)) {
        Compare-ModTime
        continue
    }
    # Get the last modified timestamp of the file
    $lastmodified = ((Get-Item $filename).LastWriteTime).ToString()
    
    # Check if the timestamp file exists
    if (-not (Test-Path $timestampfile)) {
        $lastmodified.ToString() | Out-File $timestampfile
        Write-Host "File timestamp recorded. No modification detected."
        continue
    }
    
    # Read the previous timestamp from the file
    $previous = (Get-Content $timestampfile -Raw).Trim()
    
    # Compare the current and previous timestamps
    if ($lastmodified -eq $previous) {
        # No local modification detected
    }
    else {
        Write-Host "File has been modified locally."
        rclone copyto $filename "remote_gdrive:Passwords.kdbx" --log-file $logfile --log-level INFO
        $lastmodified | Out-File $timestampfile
    }
    
    # Update the timestamp file with the new timestamp
    $lastmodified.ToString() | Out-File $timestampfile
    
    Start-Sleep -Seconds 5
    
    $now = Get-Date
    
    if ((($now - $lastCloudCheckTime).TotalMinutes -ge $cloudCheckIntervalMinutes) -or (Test-Path -Path "$checkCloudFile" -PathType Leaf)) {
        Compare-ModTime
        $lastCloudCheckTime = $now
        if (Test-Path -Path "$checkCloudFile" -PathType Leaf) {
            Remove-Item -Path $checkCloudFile -Force
        }
    }
}