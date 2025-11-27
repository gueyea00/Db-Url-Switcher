param(
    [Parameter(Mandatory = $true)]
    [string]$InputPath,

    [string]$OutputPath,

    [string]$SourceUrl = "https://yourCurrentUrl.com",

    [string]$TargetUrl = "https://NewUrlLink",

    [ValidateRange(128, 8192)]
    [int]$BufferSizeKB = 4096,

    [switch]$Force
)

if (-not (Test-Path -LiteralPath $InputPath -PathType Leaf)) {
    throw "Le fichier d'entrée `'$InputPath'` est introuvable."
}

if (-not $OutputPath) {
    $directory = Split-Path -Path $InputPath -Parent
    $fileName = [System.IO.Path]::GetFileNameWithoutExtension($InputPath)
    $extension = [System.IO.Path]::GetExtension($InputPath)
    if (-not $extension) {
        $extension = ".sql"
    }
    $OutputPath = Join-Path -Path $directory -ChildPath "$fileName`_local$extension"
}

if ((Test-Path -LiteralPath $OutputPath -PathType Leaf) -and -not $Force) {
    throw "Le fichier de sortie `'$OutputPath'` existe déjà. Utilisez l'option -Force pour l'écraser."
}

[string]$pattern = $SourceUrl
[string]$replacement = $TargetUrl
if ([string]::IsNullOrEmpty($pattern)) {
    throw "L'URL source est vide."
}

$bufferSizeBytes = $BufferSizeKB * 1024
$charBuffer = New-Object char[] ($bufferSizeBytes)
$tail = [string]::Empty
$patternLength = $pattern.Length

$inputStream = [System.IO.File]::Open($InputPath, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::Read)
try {
    $outputStream = [System.IO.File]::Open($OutputPath, [System.IO.FileMode]::Create, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None)
    try {
        $reader = New-Object System.IO.StreamReader($inputStream, [System.Text.Encoding]::UTF8, $true, $bufferSizeBytes, $true)
        $writer = New-Object System.IO.StreamWriter($outputStream, [System.Text.Encoding]::UTF8, $bufferSizeBytes, $true)

        try {
            while (($readChars = $reader.Read($charBuffer, 0, $charBuffer.Length)) -gt 0) {
                $chunk = $tail + (New-Object string ($charBuffer, 0, $readChars))

                if ($chunk.Length -gt $patternLength) {
                    $safeLength = $chunk.Length - ($patternLength - 1)
                    $safePart = $chunk.Substring(0, $safeLength)
                    $tail = $chunk.Substring($safeLength)
                } else {
                    $tail = $chunk
                    continue
                }

                $processed = $safePart.Replace($pattern, $replacement)
                $writer.Write($processed)
            }

            if ($tail.Length -gt 0) {
                $writer.Write($tail.Replace($pattern, $replacement))
            }
        }
        finally {
            $writer.Flush()
            $writer.Dispose()
            $reader.Dispose()
        }
    }
    finally {
        $outputStream.Dispose()
    }
}
finally {
    $inputStream.Dispose()
}

Write-Host "Terminé. Fichier généré : $OutputPath"

