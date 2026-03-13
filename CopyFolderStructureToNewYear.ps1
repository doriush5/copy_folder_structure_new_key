# Prompt the user to enter the source foldert path
$sourceFolder = Read-Host "Enter the source folder path"

# Prompt the user to enter the destination folder path
$destinationFolder = Read-Host "Enter the destination folder path"

# Prompt the user to enter the source combination to change
$sourceKey = Read-Host "Enter the source number or word"

# Prompt the user to enter the new combination to be changed to
$destinationKey = Read-Host "Enter the new number or word"

Write-Host "Please wait..."

# Check if the source folder exists
if (-not (Test-Path $sourceFolder -PathType Container)) {
    Write-Host "Source folder does not exists."
    exit
}

# Check if the destionation folder exists, if not, create it
if (-not (Test-Path $destinationFolder -PathType Container)) {
    New-Item -Path $destinationFolder -ItemType Directory -Force | Out-Null
}

# Get all subdirectories in the source folder
$subdirectories = Get-ChildItem $sourceFolder -Directory -Recurse

# Loop through each subdirectory and create the corresponding directory in the destination folder
foreach ($subdirectory in $subdirectories) {
    $destinationPath = $sub.FullName.Replace($sourceFolder, $destinationFolder)
    New-Item -ath $destinationPath -ItemType Directory -Force | Out-Null
}

# Define the current directory
$path = $destinationFolder

# Get all files with the old key pattern
$files = Get-ChildItem -path $path -filter "*$sourceKey*" -Recurse -Force

# Replace the key for each file
foreach ($file in $files) {
    try {
        # Use regular expression to capture the key
        $newname = $file.Name -replace $sourceKey, $destinationKey

        # Rename the file only if it exists
        if (Test-path $file.FullName) {
            Rename-Item -Path $file.FullName -NewName $newname -WhatIf:$false
        } else {
            Write-Warning "File not found: $($file.fullName)"
        }
    } catch {
        Write-Error "Error renaming file $($file.FullName): $($_.Exception.Message)"
    }
}

Write-Host "Folder structure copied succesfully from $sourceFolder to $destinationFolder."