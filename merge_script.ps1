param(
    [string]$Folder = "."
)

# Resolve folder path
$Folder = Resolve-Path $Folder

# Output file name
$output = Join-Path $Folder "merged_output.mp4"

# Temporary file list for FFmpeg
$listFile = Join-Path $Folder "file_list.txt"

# Remove old list if it exists
if (Test-Path $listFile) {
    Remove-Item $listFile
}

# Get all video files
$videos = Get-ChildItem -Path $Folder -File | Where-Object {
    $_.Extension -match "\.(mp4|mkv|avi|mov)$"
} | Sort-Object Name

# Check if videos exist
if ($videos.Count -eq 0) {
    Write-Host "No video files found in: $Folder"
    exit
}

# Build FFmpeg file list
foreach ($video in $videos) {
    Add-Content $listFile "file '$($video.FullName)'"
}

# Run FFmpeg concat
ffmpeg -f concat -safe 0 -i $listFile -c copy $output

# Clean up
Remove-Item $listFile

Write-Host "Merging complete: $output"