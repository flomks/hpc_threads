# Verwendung in Windows PowerShell 5.1 oder PowerShell 7
#   .\txt_formatieren.ps1
#   .\txt_formatieren.ps1 .\results\threads.txt
#   .\txt_formatieren.ps1 .\andere.txt -Vektor x_result
#
# Format je Zeile: Index Wert [Thread-ID]
# Es wird nur die ausgewaehlte TXT ersetzt. Kein Sortieren und kein Runden.
# Eine Zeile, die nicht vollstaendig zum Format passt, bleibt erhalten.

[CmdletBinding()]
param(
    [Parameter(Position=0)]
    [string]$Datei,
    [ValidatePattern('^[A-Za-z_][A-Za-z0-9_]*$')]
    [string]$Vektor = 'c'
)

$ErrorActionPreference = 'Stop'
if ([string]::IsNullOrWhiteSpace($Datei)) {
    $Datei = Read-Host 'Welche TXT-Datei? Pfad eingeben oder hineinziehen (Enter bricht ab)'
}
if ([string]::IsNullOrWhiteSpace($Datei)) { return }

# Auch aus dem Explorer kopierte Pfade mit Leerzeichen akzeptieren.
$Datei = ($Datei.Trim() -replace '^&\s+', '').Trim().Trim([char]34).Trim([char]39)
$ziel = Get-Item -LiteralPath $Datei -ErrorAction Stop
if ($ziel -isnot [System.IO.FileInfo] -or $ziel.Extension -ine '.txt') {
    throw 'Bitte eine vorhandene Datei mit der Endung .txt angeben.'
}

# Die BOM von UTF-16-Dateien aus Windows PowerShell erkennt ReadAllText.
# Bei unlesbaren UTF-8-Daten abbrechen, statt Zeichen zu verlieren.
$utf8 = [System.Text.UTF8Encoding]::new($false, $true)
$text = [System.IO.File]::ReadAllText($ziel.FullName, $utf8)
if ($text.Contains([string][char]0)) {
    throw 'Unklare Textkodierung. Die Datei bleibt unveraendert.'
}
$teile = [regex]::Split($text, '(\r\n|\r|\n)')
$umbruch = if ($teile.Length -gt 1) { $teile[1] } else { [Environment]::NewLine }

# Alle Felder sind Zeichenketten. So bleiben auch grosse IDs und Nachkommastellen exakt.
$zahl = '[+-]?(?:(?:[0-9]+(?:[.,][0-9]*)?|[.,][0-9]+)(?:[eE][+-]?[0-9]+)?|inf(?:inity)?|nan)'
$element = [regex]::Escape($Vektor) + '\s*\[\s*(?<index>[0-9]+)\s*\]\s*=\s*(?<wert>' + $zahl + ')'
$kennung = '(?:\[|\()?\s*(?:p?thread(?:[ _-]*id)?|tid|id)\s*[:=#]?\s*(?<tid>0x[0-9a-f]+|[+-]?[0-9]+)\s*(?:\]|\))?'
$trenner = '\s*(?:->|[:;,|/-])?\s*'
$optionen = [System.Text.RegularExpressions.RegexOptions]::IgnoreCase -bor [System.Text.RegularExpressions.RegexOptions]::CultureInvariant
$ohneID = [regex]::new('^(?:' + $element + '(?:\s+|$))+$', $optionen)
$idVorne = [regex]::new('^' + $kennung + $trenner + $element + '$', $optionen)
$idHinten = [regex]::new('^' + $element + $trenner + $kennung + '$', $optionen)

$anzahl = 0
$mitID = 0
for ($i = 0; $i -lt $teile.Length; $i += 2) {
    $zeile = $teile[$i].Trim()
    if ($zeile.Length -eq 0) { continue }

    # Einzelne oder mehrere Eintraege wie "c[0] = 3.0 c[1] = 5.0".
    $fund = $ohneID.Match($zeile)
    if ($fund.Success) {
        $indizes = $fund.Groups['index'].Captures
        $werte = $fund.Groups['wert'].Captures
        $zeilen = for ($j = 0; $j -lt $indizes.Count; $j++) {
            $indizes[$j].Value + ' ' + $werte[$j].Value
        }
        $teile[$i] = $zeilen -join $umbruch
        $anzahl += $indizes.Count
        continue
    }

    # Beispiele: "Thread 2: c[4] = 11.0" und "c[4] = 11.0 (Thread-ID: 2)".
    $fund = $idVorne.Match($zeile)
    if (-not $fund.Success) { $fund = $idHinten.Match($zeile) }
    if ($fund.Success) {
        $teile[$i] = $fund.Groups['index'].Value + ' ' + $fund.Groups['wert'].Value + ' ' + $fund.Groups['tid'].Value
        $anzahl++
        $mitID++
    }
}

if ($anzahl -eq 0) {
    Write-Host "Keine neuen Eintraege im Format $Vektor[i] = Wert. Datei unveraendert."
    return
}

# Erst vollstaendig schreiben und pruefen, dann im selben Ordner ersetzen.
# Bei einem zweiten Aufruf bleiben bereits formatierte Zeilen unveraendert.
$neu = $teile -join ''
$temp = Join-Path $ziel.DirectoryName ([System.IO.Path]::GetRandomFileName())
try {
    [System.IO.File]::WriteAllText($temp, $neu, $utf8)
    if (-not [string]::Equals([System.IO.File]::ReadAllText($temp, $utf8), $neu, [StringComparison]::Ordinal)) {
        throw 'Pruefung der neuen Datei fehlgeschlagen. Abbruch.'
    }
    if (-not [string]::Equals([System.IO.File]::ReadAllText($ziel.FullName, $utf8), $text, [StringComparison]::Ordinal)) {
        throw 'Die TXT hat sich inzwischen geaendert. Bitte nach Programmende erneut starten.'
    }
    [System.IO.File]::Replace($temp, $ziel.FullName, [System.Management.Automation.Language.NullString]::Value)
}
finally {
    if ([System.IO.File]::Exists($temp)) { [System.IO.File]::Delete($temp) }
}
Write-Host "$anzahl Eintraege formatiert, davon $mitID mit Thread-ID. Gespeichert in $($ziel.FullName)"
