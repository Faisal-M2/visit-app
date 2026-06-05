$ErrorActionPreference = 'Stop'

$outputDir = Join-Path (Get-Location) 'outputs'
$workDir = Join-Path $outputDir 'user_features_xlsx_build'
$xlsxPath = Join-Path $outputDir 'implemented_user_features_by_page.xlsx'

if (Test-Path $workDir) {
  Remove-Item -LiteralPath $workDir -Recurse -Force
}
New-Item -ItemType Directory -Force -Path $workDir | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $workDir '_rels') | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $workDir 'xl') | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $workDir 'xl\_rels') | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $workDir 'xl\worksheets') | Out-Null

$rows = @(
  @{ Page = 'Bottom navigation'; Feature = 'Move between Home, Favorites, Tickets, and Essentials.'; Notes = 'Main app navigation.' }
  @{ Page = 'Top app bar'; Feature = 'Choose a Sharqia region such as Khobar, Dammam, Ahsa, Jubail, or Qatif.'; Notes = 'Changes the selected area shown in the app.' }
  @{ Page = 'Top app bar'; Feature = 'Switch between English and Arabic.'; Notes = 'Language switcher is available from the app bar.' }
  @{ Page = 'Top app bar'; Feature = 'Open search from anywhere in the main app.'; Notes = 'Search icon opens the search page.' }

  @{ Page = 'Home page'; Feature = 'Browse featured events and places.'; Notes = 'Main discovery cards on Home.' }
  @{ Page = 'Home page'; Feature = 'Browse Home sections for events, offers, attractions, experiences, store items, and updates.'; Notes = 'Content appears in multiple Home sections.' }
  @{ Page = 'Home page'; Feature = 'Filter the Home feed by the selected Home category or season.'; Notes = 'Horizontal circular filter row.' }
  @{ Page = 'Home page'; Feature = 'Open a featured item or Home card to see more details.'; Notes = 'Cards lead to destination or event details when available.' }
  @{ Page = 'Home page'; Feature = 'Open the sign-in or create-account prompt from Home.'; Notes = 'Shown to guests.' }

  @{ Page = 'Search page'; Feature = 'Search destinations by name, subtitle, or summary.'; Notes = 'Search uses loaded destination data.' }
  @{ Page = 'Search page'; Feature = 'Open a destination directly from search results.'; Notes = 'Result rows open the detail page.' }
  @{ Page = 'Search page'; Feature = 'Clear the current search text.'; Notes = 'Clear button appears while typing.' }

  @{ Page = 'Destination detail page'; Feature = 'View destination photos, description, rating, price, and useful visit information.'; Notes = 'Main detail experience.' }
  @{ Page = 'Destination detail page'; Feature = 'Add or remove the destination from favorites.'; Notes = 'Heart button in the detail header.' }
  @{ Page = 'Destination detail page'; Feature = 'Get directions to a destination.'; Notes = 'Getting-there action opens transport choices.' }
  @{ Page = 'Destination detail page'; Feature = 'Open Google Maps for a destination.'; Notes = 'Uses an external map link.' }
  @{ Page = 'Destination detail page'; Feature = 'Open Uber or Careem options.'; Notes = 'Transport shortcuts are shown in the getting-there sheet.' }
  @{ Page = 'Destination detail page'; Feature = 'Open the destination website when available.'; Notes = 'Shows feedback if there is no website.' }
  @{ Page = 'Destination detail page'; Feature = 'Share a destination with another person.'; Notes = 'Uses the device share sheet.' }
  @{ Page = 'Destination detail page'; Feature = 'Book a free ticket after signing in.'; Notes = 'Creates a ticket through the ticket service.' }
  @{ Page = 'Destination detail page'; Feature = 'Start paid ticket checkout.'; Notes = 'Paid destinations open the payment page.' }

  @{ Page = 'Authentication page'; Feature = 'Create an account with email and password.'; Notes = 'Uses Supabase sign-up.' }
  @{ Page = 'Authentication page'; Feature = 'Sign in with email and password.'; Notes = 'Uses Supabase sign-in.' }
  @{ Page = 'Authentication page'; Feature = 'Reset a forgotten password.'; Notes = 'Sends a password reset email.' }
  @{ Page = 'Authentication page'; Feature = 'Continue as a guest when the flow allows it.'; Notes = 'Guest option appears outside required sign-in flows.' }

  @{ Page = 'Account page'; Feature = 'View profile name and email.'; Notes = 'Shown after sign-in.' }
  @{ Page = 'Account page'; Feature = 'Open My Tickets from the account page.'; Notes = 'Shortcut to the ticket wallet.' }
  @{ Page = 'Account page'; Feature = 'Sign out.'; Notes = 'Includes confirmation.' }
  @{ Page = 'Account page'; Feature = 'Request account deletion.'; Notes = 'Shows confirmation and calls the account deletion flow.' }

  @{ Page = 'Favorites page'; Feature = 'View saved favorite destinations.'; Notes = 'Shows saved favorite cards.' }
  @{ Page = 'Favorites page'; Feature = 'Open a saved favorite destination.'; Notes = 'Favorite cards open the detail page.' }
  @{ Page = 'Favorites page'; Feature = 'Remove a destination from favorites.'; Notes = 'Heart button removes it.' }

  @{ Page = 'Payment page'; Feature = 'Pay for a ticket by card.'; Notes = 'Uses the Moyasar card checkout form.' }
  @{ Page = 'Payment page'; Feature = 'Complete 3D Secure card verification.'; Notes = 'Handles bank verification in a web view.' }
  @{ Page = 'Payment page'; Feature = 'See payment success or failure messages.'; Notes = 'Shows clear checkout feedback.' }
  @{ Page = 'Payment page'; Feature = 'Use Apple Pay when it is configured and supported.'; Notes = 'Available only on supported surfaces with merchant setup.' }

  @{ Page = 'Tickets page'; Feature = 'View booked tickets.'; Notes = 'Ticket wallet lists the user tickets.' }
  @{ Page = 'Tickets page'; Feature = 'Open a ticket QR code.'; Notes = 'QR sheet opens from a ticket card.' }
  @{ Page = 'Tickets page'; Feature = 'Refresh a ticket QR code.'; Notes = 'Calls the QR refresh flow.' }
  @{ Page = 'Tickets page'; Feature = 'See ticket title, image, status, and valid-until information.'; Notes = 'Ticket cards include display details.' }

  @{ Page = 'Staff scanner page'; Feature = 'Scan visitor ticket QR codes.'; Notes = 'Staff scanner uses the device camera.' }
  @{ Page = 'Staff scanner page'; Feature = 'See whether a scanned ticket is accepted or not accepted.'; Notes = 'Scan result dialog shows the outcome.' }
  @{ Page = 'Staff scanner page'; Feature = 'Avoid accidental duplicate scans.'; Notes = 'Repeated scans are blocked for a short time.' }
  @{ Page = 'Staff scanner page'; Feature = 'See camera or scanner error messages.'; Notes = 'Camera error state is handled.' }

  @{ Page = 'Essentials page'; Feature = 'Open My Tickets from Essentials.'; Notes = 'My Booking opens the ticket wallet.' }
  @{ Page = 'Essentials page'; Feature = 'Call emergency number 911.'; Notes = 'Phone call link.' }
  @{ Page = 'Essentials page'; Feature = 'Call ambulance number 997.'; Notes = 'Phone call link.' }
  @{ Page = 'Essentials page'; Feature = 'Call civil defense number 998.'; Notes = 'Phone call link.' }
  @{ Page = 'Essentials page'; Feature = 'Call tourism support number 930.'; Notes = 'Phone call link.' }
  @{ Page = 'Essentials page'; Feature = 'Open useful travel apps and websites.'; Notes = 'External links open outside the app.' }
  @{ Page = 'Essentials page'; Feature = 'Open travel guide links.'; Notes = 'External guide links.' }
  @{ Page = 'Essentials page'; Feature = 'Open mobile network provider links.'; Notes = 'STC, Mobily, and Zain links.' }
  @{ Page = 'Essentials page'; Feature = 'Open weather links.'; Notes = 'Weather resources open outside the app.' }
)

function Escape-Xml([string]$value) {
  return [System.Security.SecurityElement]::Escape($value)
}

function CellRef([int]$col, [int]$row) {
  $letters = ''
  while ($col -gt 0) {
    $mod = ($col - 1) % 26
    $letters = [char](65 + $mod) + $letters
    $col = [math]::Floor(($col - 1) / 26)
  }
  return "$letters$row"
}

function InlineCell([int]$col, [int]$row, [string]$text, [int]$style = 0) {
  $ref = CellRef $col $row
  $escaped = Escape-Xml $text
  return "<c r=`"$ref`" t=`"inlineStr`" s=`"$style`"><is><t>$escaped</t></is></c>"
}

$sheetRows = New-Object System.Collections.Generic.List[string]
$sheetRows.Add("<row r=`"1`" ht=`"28`" customHeight=`"1`">$(InlineCell 1 1 'Implemented User Features by Page' 1)</row>")
$sheetRows.Add("<row r=`"2`" ht=`"18`" customHeight=`"1`">$(InlineCell 1 2 'Simple list of user-facing functions currently implemented in the app.' 4)</row>")
$sheetRows.Add("<row r=`"3`" ht=`"24`" customHeight=`"1`">$(InlineCell 1 3 'Page / Area' 2)$(InlineCell 2 3 'What the user can do' 2)$(InlineCell 3 3 'Simple note' 2)</row>")

$rowNumber = 4
foreach ($row in $rows) {
  $sheetRows.Add("<row r=`"$rowNumber`" ht=`"36`" customHeight=`"1`">$(InlineCell 1 $rowNumber $row.Page 3)$(InlineCell 2 $rowNumber $row.Feature 5)$(InlineCell 3 $rowNumber $row.Notes 5)</row>")
  $rowNumber++
}

$lastRow = $rowNumber - 1
$sheetXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheetViews>
    <sheetView workbookViewId="0">
      <pane ySplit="3" topLeftCell="A4" activePane="bottomLeft" state="frozen"/>
      <selection pane="bottomLeft"/>
    </sheetView>
  </sheetViews>
  <sheetFormatPr defaultRowHeight="18"/>
  <cols>
    <col min="1" max="1" width="24" customWidth="1"/>
    <col min="2" max="2" width="64" customWidth="1"/>
    <col min="3" max="3" width="44" customWidth="1"/>
  </cols>
  <sheetData>
    $($sheetRows -join "`n    ")
  </sheetData>
  <mergeCells count="2">
    <mergeCell ref="A1:C1"/>
    <mergeCell ref="A2:C2"/>
  </mergeCells>
  <autoFilter ref="A3:C$lastRow"/>
  <pageMargins left="0.5" right="0.5" top="0.75" bottom="0.75" header="0.3" footer="0.3"/>
</worksheet>
"@

$stylesXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <fonts count="5">
    <font><sz val="11"/><color rgb="FF1F2937"/><name val="Calibri"/></font>
    <font><b/><sz val="16"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>
    <font><b/><sz val="11"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>
    <font><b/><sz val="11"/><color rgb="FF111827"/><name val="Calibri"/></font>
    <font><i/><sz val="10"/><color rgb="FF6B7280"/><name val="Calibri"/></font>
  </fonts>
  <fills count="5">
    <fill><patternFill patternType="none"/></fill>
    <fill><patternFill patternType="gray125"/></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FF111827"/><bgColor indexed="64"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FF8C0D78"/><bgColor indexed="64"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFF3F4F6"/><bgColor indexed="64"/></patternFill></fill>
  </fills>
  <borders count="2">
    <border><left/><right/><top/><bottom/><diagonal/></border>
    <border><left style="thin"><color rgb="FFE5E7EB"/></left><right style="thin"><color rgb="FFE5E7EB"/></right><top style="thin"><color rgb="FFE5E7EB"/></top><bottom style="thin"><color rgb="FFE5E7EB"/></bottom><diagonal/></border>
  </borders>
  <cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>
  <cellXfs count="6">
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>
    <xf numFmtId="0" fontId="1" fillId="2" borderId="0" xfId="0" applyFont="1" applyFill="1"><alignment horizontal="center" vertical="center"/></xf>
    <xf numFmtId="0" fontId="2" fillId="3" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1"><alignment horizontal="center" vertical="center"/></xf>
    <xf numFmtId="0" fontId="3" fillId="4" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1"><alignment vertical="top" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="4" fillId="0" borderId="0" xfId="0" applyFont="1"><alignment horizontal="center" vertical="center"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyFont="1" applyBorder="1"><alignment vertical="top" wrapText="1"/></xf>
  </cellXfs>
  <cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>
</styleSheet>
"@

$contentTypesXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
  <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
  <Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>
</Types>
"@

$relsXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>
"@

$workbookXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets>
    <sheet name="Features by Page" sheetId="1" r:id="rId1"/>
  </sheets>
</workbook>
"@

$workbookRelsXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
</Relationships>
"@

Set-Content -LiteralPath (Join-Path $workDir '[Content_Types].xml') -Value $contentTypesXml -Encoding UTF8
Set-Content -LiteralPath (Join-Path $workDir '_rels\.rels') -Value $relsXml -Encoding UTF8
Set-Content -LiteralPath (Join-Path $workDir 'xl\workbook.xml') -Value $workbookXml -Encoding UTF8
Set-Content -LiteralPath (Join-Path $workDir 'xl\_rels\workbook.xml.rels') -Value $workbookRelsXml -Encoding UTF8
Set-Content -LiteralPath (Join-Path $workDir 'xl\styles.xml') -Value $stylesXml -Encoding UTF8
Set-Content -LiteralPath (Join-Path $workDir 'xl\worksheets\sheet1.xml') -Value $sheetXml -Encoding UTF8

if (Test-Path $xlsxPath) {
  Remove-Item -LiteralPath $xlsxPath -Force
}

$zipPath = [System.IO.Path]::ChangeExtension($xlsxPath, '.zip')
if (Test-Path $zipPath) {
  Remove-Item -LiteralPath $zipPath -Force
}

Compress-Archive -Path (Join-Path $workDir '*') -DestinationPath $zipPath -Force
Move-Item -LiteralPath $zipPath -Destination $xlsxPath -Force

Write-Output $xlsxPath
