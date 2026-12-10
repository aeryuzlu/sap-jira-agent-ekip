# build_spec_docx.ps1 -Json <spec.json> -OutFile <cikti.docx>
# Fonksiyonel+teknik spec'i JSON'dan .docx'e cevirir (OOXML + .NET zip; Word/Python gerekmez).
# JSON: { "key":"TILES-819", "title":"...", "meta":[["Alan","Deger"],...],
#         "sections":[ {"type":"h","text":"1. Amac"}, {"type":"p","text":"... **kalin** ..."},
#                      {"type":"b","items":["madde 1","madde 2"]}, {"type":"c","text":"kod\nsatirlari"},
#                      {"type":"t","header":["No","Gereksinim"],"rows":[["FS-01","..."]]} ] }
param([Parameter(Mandatory)][string]$Json, [Parameter(Mandatory)][string]$OutFile)
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
function X($s) { [Security.SecurityElement]::Escape("$s") }
function Run($t, [switch]$b) { $rp = if ($b) { '<w:rPr><w:b/></w:rPr>' } else { '' }; "<w:r>$rp<w:t xml:space=`"preserve`">$(X $t)</w:t></w:r>" }
function Para($t, $style = '', [switch]$b) {
  $pp = if ($style) { "<w:pPr><w:pStyle w:val=`"$style`"/></w:pPr>" } else { '' }
  # **kalın** işaretini destekle
  $runs = ''
  $parts = [regex]::Split($t, '(\*\*[^*]+\*\*)')
  foreach ($p in $parts) { if ($p -match '^\*\*(.+)\*\*$') { $runs += Run $Matches[1] -b } elseif ($p) { $runs += if ($b) { Run $p -b } else { Run $p } } }
  "<w:p>$pp$runs</w:p>"
}
function Tbl($hdr, $rows) {
  $w = [int](9000 / $hdr.Count)
  $s = '<w:tbl><w:tblPr><w:tblStyle w:val="TableGrid"/><w:tblW w:w="5000" w:type="pct"/><w:tblBorders><w:top w:val="single" w:sz="4" w:color="999999"/><w:left w:val="single" w:sz="4" w:color="999999"/><w:bottom w:val="single" w:sz="4" w:color="999999"/><w:right w:val="single" w:sz="4" w:color="999999"/><w:insideH w:val="single" w:sz="4" w:color="999999"/><w:insideV w:val="single" w:sz="4" w:color="999999"/></w:tblBorders></w:tblPr><w:tblGrid>'
  foreach ($h in $hdr) { $s += "<w:gridCol w:w=`"$w`"/>" }
  $s += '</w:tblGrid><w:tr>'
  foreach ($h in $hdr) { $s += "<w:tc><w:tcPr><w:shd w:val=`"clear`" w:color=`"auto`" w:fill=`"1F3A5E`"/></w:tcPr><w:p><w:r><w:rPr><w:b/><w:color w:val=`"FFFFFF`"/></w:rPr><w:t xml:space=`"preserve`">$(X $h)</w:t></w:r></w:p></w:tc>" }
  $s += '</w:tr>'
  foreach ($r in $rows) { $s += '<w:tr>'; foreach ($c in $r) { $s += "<w:tc>$(Para $c)</w:tc>" }; $s += '</w:tr>' }
  $s + '</w:tbl><w:p/>'
}

$styles = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
<w:docDefaults><w:rPrDefault><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:sz w:val="20"/><w:lang w:val="tr-TR"/></w:rPr></w:rPrDefault><w:pPrDefault><w:pPr><w:spacing w:after="100" w:line="264" w:lineRule="auto"/></w:pPr></w:pPrDefault></w:docDefaults>
<w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/></w:style>
<w:style w:type="paragraph" w:styleId="Title"><w:name w:val="Title"/><w:basedOn w:val="Normal"/><w:pPr><w:spacing w:after="200"/></w:pPr><w:rPr><w:b/><w:color w:val="1F3A5E"/><w:sz w:val="34"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Heading1"><w:name w:val="heading 1"/><w:basedOn w:val="Normal"/><w:pPr><w:keepNext/><w:spacing w:before="280" w:after="100"/><w:outlineLvl w:val="0"/></w:pPr><w:rPr><w:b/><w:color w:val="1F3A5E"/><w:sz w:val="26"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Bullet"><w:name w:val="Bullet"/><w:basedOn w:val="Normal"/><w:pPr><w:ind w:left="360" w:hanging="220"/><w:spacing w:after="60"/></w:pPr></w:style>
<w:style w:type="paragraph" w:styleId="Code"><w:name w:val="Code"/><w:basedOn w:val="Normal"/><w:pPr><w:shd w:val="clear" w:color="auto" w:fill="F2F2F2"/><w:spacing w:after="0"/></w:pPr><w:rPr><w:rFonts w:ascii="Consolas" w:hAnsi="Consolas"/><w:sz w:val="17"/></w:rPr></w:style>
<w:style w:type="table" w:styleId="TableGrid"><w:name w:val="Table Grid"/><w:tblPr><w:tblCellMar><w:left w:w="80" w:type="dxa"/><w:right w:w="80" w:type="dxa"/></w:tblCellMar></w:tblPr></w:style>
</w:styles>
'@

function Build($key, $title, $meta, $sections) {
  $body = Para "$key – $title" 'Title'
  $body += Tbl @('Alan', 'Değer') $meta
  foreach ($s in $sections) {
    switch ($s[0]) {
      'h' { $body += Para $s[1] 'Heading1' }
      'p' { $body += Para $s[1] }
      'b' { foreach ($l in $s[1]) { $body += Para ("•  " + $l) 'Bullet' } }
      'c' { foreach ($l in ($s[1] -split "`n")) { $body += Para $l 'Code' }; $body += '<w:p/>' }
      't' { $body += Tbl $s[1] $s[2] }
    }
  }
  $doc = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body>' + $body + '<w:sectPr><w:pgSz w:w="11906" w:h="16838"/><w:pgMar w:top="1134" w:right="1134" w:bottom="1134" w:left="1134" w:header="567" w:footer="567" w:gutter="0"/></w:sectPr></w:body></w:document>'
  $parts = [ordered]@{
    '[Content_Types].xml'          = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/><Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/></Types>'
    '_rels/.rels'                  = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/></Relationships>'
    'word/_rels/document.xml.rels' = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/></Relationships>'
    'word/styles.xml'              = $styles
    'word/document.xml'            = $doc
  }
  $file = $OutFile
  if (Test-Path $file) { Remove-Item $file }
  $zip = [IO.Compression.ZipFile]::Open($file, 'Create')
  $enc = New-Object Text.UTF8Encoding($false)
  foreach ($k in $parts.Keys) { $e = $zip.CreateEntry($k); $w = New-Object IO.StreamWriter($e.Open(), $enc); $w.Write($parts[$k]); $w.Close() }
  $zip.Dispose()
  $file
}


$spec = Get-Content -Raw -Encoding UTF8 $Json | ConvertFrom-Json
$meta = @(); foreach ($m in $spec.meta) { $meta += , @($m[0], $m[1]) }
$sections = @()
foreach ($s in $spec.sections) {
  switch ($s.type) {
    'h' { $sections += , @('h', $s.text) }
    'p' { $sections += , @('p', $s.text) }
    'b' { $sections += , @('b', @($s.items)) }
    'c' { $sections += , @('c', $s.text) }
    't' { $rows = @(); foreach ($r in $s.rows) { $rows += , @($r) }; $sections += , @('t', @($s.header), $rows) }
  }
}
$f = Build $spec.key $spec.title $meta $sections
Write-Output "OK $f"