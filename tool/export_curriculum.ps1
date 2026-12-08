$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.IO.Compression.FileSystem
$projectRoot = Split-Path -Parent $PSScriptRoot
$records = @()

Get-ChildItem -LiteralPath $projectRoot -Filter '*.docx' | Sort-Object Name | ForEach-Object {
  $zip = [System.IO.Compression.ZipFile]::OpenRead($_.FullName)
  try {
    $entry = $zip.GetEntry('word/document.xml')
    if ($null -eq $entry) {
      throw "Missing Word document content in $($_.Name)"
    }

    $reader = [System.IO.StreamReader]::new($entry.Open())
    try { [xml]$xml = $reader.ReadToEnd() } finally { $reader.Dispose() }

    $namespace = [System.Xml.XmlNamespaceManager]::new($xml.NameTable)
    $namespace.AddNamespace('w', 'http://schemas.openxmlformats.org/wordprocessingml/2006/main')
    $paragraphs = @(
      foreach ($paragraph in $xml.SelectNodes('//w:body//w:p', $namespace)) {
        $text = ($paragraph.SelectNodes('.//w:t', $namespace) | ForEach-Object { $_.'#text' }) -join ''
        $text = $text.Trim()
        if ($text) { $text }
      }
    )

    $records += [ordered]@{ source = $_.Name; paragraphs = $paragraphs }
  } finally {
    $zip.Dispose()
  }
}

if ($records.Count -ne 8) {
  throw "Expected 8 curriculum DOCX files, found $($records.Count)."
}

$json = ConvertTo-Json -InputObject ([ordered]@{ version = 1; documents = $records }) -Depth 8
$assetPath = Join-Path $projectRoot 'assets/curriculum.json'
[System.IO.File]::WriteAllText($assetPath, $json, [System.Text.UTF8Encoding]::new($false))
Write-Output "Exported $($records.Count) curriculum documents to assets/curriculum.json"
