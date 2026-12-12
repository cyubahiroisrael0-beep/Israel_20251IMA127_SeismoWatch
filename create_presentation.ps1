$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$outDir = Join-Path $root 'docs\presentation'
$pptxPath = Join-Path $outDir 'b_20251IMA127_Israel_SeismoWatch_presentation.pptx'
$pdfPath = Join-Path $outDir 'b_20251IMA127_Israel_SeismoWatch_presentation.pdf'

$ppt = New-Object -ComObject PowerPoint.Application
$ppt.Visible = -1
Start-Sleep -Seconds 2
$pres = $ppt.Presentations.Add()
$pres.PageSetup.SlideSize = 16
$pres.PageSetup.SlideWidth = 960
$pres.PageSetup.SlideHeight = 540

$navy = '10243A'
$navy2 = '183651'
$teal = '12A89D'
$cyan = '6BD6CD'
$orange = 'F1A45B'
$red = 'D95D5D'
$green = '4DAE8B'
$yellow = 'E7C95A'
$paper = 'F4F7FA'
$white = 'FFFFFF'
$ink = '20364A'
$muted = '63788C'
$lineColor = 'DCE5EC'

function Get-Rgb([string]$hex) {
  $r = [Convert]::ToInt32($hex.Substring(0, 2), 16)
  $g = [Convert]::ToInt32($hex.Substring(2, 2), 16)
  $b = [Convert]::ToInt32($hex.Substring(4, 2), 16)
  return ($r + ($g -shl 8) + ($b -shl 16))
}

function Add-Rect($slide, [double]$x, [double]$y, [double]$w, [double]$h, [string]$fill, [bool]$rounded = $false, [string]$stroke = '') {
  $shapeType = 1
  if ($rounded) { $shapeType = 5 }
  $shape = $slide.Shapes.AddShape($shapeType, $x, $y, $w, $h)
  $shape.Fill.ForeColor.RGB = Get-Rgb $fill
  $shape.Line.Visible = 0
  if ($stroke -ne '') {
    $shape.Line.Visible = -1
    $shape.Line.ForeColor.RGB = Get-Rgb $stroke
    $shape.Line.Weight = 1
  }
  return $shape
}

function Add-Text($slide, [double]$x, [double]$y, [double]$w, [double]$h, [string]$text, [double]$size = 18, [string]$color = $ink, [bool]$bold = $false, [string]$font = 'Aptos', [int]$align = 1) {
  $shape = $slide.Shapes.AddTextbox(1, $x, $y, $w, $h)
  $shape.Fill.Visible = 0
  $shape.Line.Visible = 0
  $shape.TextFrame.MarginLeft = 0
  $shape.TextFrame.MarginRight = 0
  $shape.TextFrame.MarginTop = 0
  $shape.TextFrame.MarginBottom = 0
  $shape.TextFrame.WordWrap = -1
  $shape.TextFrame.AutoSize = 0
  $range = $shape.TextFrame.TextRange
  $range.Text = $text
  $range.Font.Name = $font
  $range.Font.Size = $size
  $range.Font.Bold = $bold
  $range.Font.Color.RGB = Get-Rgb $color
  $range.ParagraphFormat.Alignment = $align
  return $shape
}

function Add-RelationArrow($slide, [double]$x1, [double]$y1, [double]$x2, [double]$y2) {
  $line = $slide.Shapes.AddLine($x1, $y1, $x2, $y2)
  $line.Line.ForeColor.RGB = Get-Rgb $teal
  $line.Line.Weight = 1.75
  $line.Line.EndArrowheadStyle = 3
}

function Add-Card($slide, [double]$x, [double]$y, [double]$w, [double]$h, [string]$eyebrow, [string]$title, [string]$body, [string]$accent = $teal) {
  Add-Rect $slide $x $y $w $h $white $true $lineColor | Out-Null
  Add-Rect $slide ($x + 16) ($y + 17) 5 ($h - 34) $accent $true | Out-Null
  Add-Text $slide ($x + 34) ($y + 17) ($w - 50) 18 $eyebrow.ToUpper() 9 $accent $true | Out-Null
  Add-Text $slide ($x + 34) ($y + 40) ($w - 50) 30 $title 18 $navy $true | Out-Null
  Add-Text $slide ($x + 34) ($y + 77) ($w - 52) ($h - 88) $body 12 $muted $false | Out-Null
}

function New-Slide([string]$section, [string]$title, [int]$number) {
  $slide = $pres.Slides.Add($pres.Slides.Count + 1, 12)
  $slide.FollowMasterBackground = 0
  $slide.Background.Fill.ForeColor.RGB = Get-Rgb $paper
  Add-Rect $slide 0 0 960 7 $teal | Out-Null
  Add-Text $slide 46 27 850 17 $section.ToUpper() 9 $teal $true | Out-Null
  Add-Text $slide 46 48 868 42 $title 27 $navy $true | Out-Null
  Add-Rect $slide 46 504 868 1 $lineColor | Out-Null
  Add-Text $slide 46 513 700 16 'SEISMOWATCH KIVU  |  INSY 8311  |  CYUBAHIRO Israel' 8 $muted $false | Out-Null
  Add-Text $slide 872 511 42 17 ([string]$number).PadLeft(2, '0') 9 $muted $true 'Aptos' 3 | Out-Null
  return $slide
}

function Add-Pill($slide, [double]$x, [double]$y, [double]$w, [string]$label, [string]$color) {
  Add-Rect $slide $x $y $w 25 $color $true | Out-Null
  Add-Text $slide $x ($y + 5) $w 15 $label 9 $white $true 'Aptos' 2 | Out-Null
}

function Add-Metric($slide, [double]$x, [double]$y, [double]$w, [string]$value, [string]$label, [string]$accent = $teal) {
  Add-Rect $slide $x $y $w 86 $white $true $lineColor | Out-Null
  Add-Text $slide ($x + 13) ($y + 11) ($w - 26) 35 $value 25 $accent $true | Out-Null
  Add-Text $slide ($x + 13) ($y + 51) ($w - 26) 20 $label 10 $muted $false | Out-Null
}

# 1. Cover
$s = $pres.Slides.Add(1, 12)
$s.FollowMasterBackground = 0
$s.Background.Fill.ForeColor.RGB = Get-Rgb $navy
Add-Rect $s 0 0 12 540 $teal | Out-Null
Add-Text $s 64 58 700 20 'DATABASE DEVELOPMENT WITH PL/SQL  |  FINAL PROJECT' 11 $cyan $true | Out-Null
Add-Text $s 64 128 700 105 'SeismoWatch' 54 $white $true | Out-Null
Add-Text $s 64 203 700 65 'Kivu' 54 $cyan $true | Out-Null
Add-Text $s 67 287 650 58 'Earthquake register, alert classification\nand response tracking for the Great Lakes' 21 $white $false | Out-Null
Add-Rect $s 67 380 520 1 '456177' | Out-Null
Add-Text $s 67 398 550 22 'CYUBAHIRO Israel  |  20251IMA127  |  Group B' 14 $white $true | Out-Null
Add-Text $s 67 428 610 22 'INSY 8311  |  Instructor: Eric Maniraguha' 12 'C4D0DC' $false | Out-Null
Add-Rect $s 747 91 155 350 $navy2 $true | Out-Null
Add-Text $s 765 127 120 18 'LIVE DATASET' 9 $cyan $true 'Aptos' 2 | Out-Null
Add-Text $s 762 165 125 60 '835' 42 $white $true 'Aptos Display' 2 | Out-Null
Add-Text $s 770 225 112 20 'SOURCE EVENTS' 10 'C4D0DC' $true 'Aptos' 2 | Out-Null
Add-Rect $s 777 266 95 1 '456177' | Out-Null
Add-Text $s 762 290 125 60 '345' 42 $white $true 'Aptos Display' 2 | Out-Null
Add-Text $s 770 350 112 20 'ALERTS' 10 'C4D0DC' $true 'Aptos' 2 | Out-Null
Add-Text $s 66 492 620 18 'Oracle PDB: b_20251ima127_israel_seismo_db' 9 '9FB0BF' $false | Out-Null

# 2. Executive overview
$s = New-Slide '01 / Executive overview' 'A local workflow around real earthquake data' 2
Add-Card $s 46 119 275 157 'The gap' 'A catalogue is not a case tracker' 'USGS publishes event observations. Local teams also need a place to classify alerts, record response actions, and review operational status.' $orange
Add-Card $s 342 119 275 157 'The response' 'One relational workflow' 'SeismoWatch Kivu models zones, events, alert rules, alerts, responders, response actions, and audit records in Oracle.' $teal
Add-Card $s 638 119 276 157 'The result' 'Working database + dashboard' 'The Oracle PDB contains the loaded catalogue and alerts. A read-only Streamlit app surfaces counts, alert levels, trends, and records.' $cyan
Add-Metric $s 46 316 200 '836' 'events incl. 1 replay' $teal
Add-Metric $s 260 316 200 '345' 'alerts incl. replay' $orange
Add-Metric $s 474 316 200 '4' 'project alert levels' $yellow
Add-Metric $s 688 316 226 '0' 'duplicate source IDs' $green
Add-Text $s 48 426 860 42 'Prototype scope: regional monitoring and workflow demonstration - not an official earthquake warning service.' 13 $muted $false | Out-Null

# 3. Problem and objectives
$s = New-Slide '02 / Motivation' 'From event feed to accountable response' 3
Add-Text $s 48 118 415 26 'THE OPERATIONAL PROBLEM' 11 $teal $true | Out-Null
Add-Text $s 48 151 400 112 'Earthquake catalogues answer "what happened?"\nThey do not, by themselves, answer:\n- Which local alert level applies?\n- Who acknowledged or acted?\n- Is the case still open?' 17 $ink $false | Out-Null
Add-Rect $s 485 119 2 300 $lineColor | Out-Null
Add-Text $s 525 118 380 26 'PROJECT OBJECTIVES' 11 $teal $true | Out-Null
Add-Card $s 525 153 177 116 '01' 'Normalize' 'Design a relational schema through 3NF.' $teal
Add-Card $s 714 153 190 116 '02' 'Validate' 'Load, clean, and constrain USGS records.' $cyan
Add-Card $s 525 286 177 116 '03' 'Classify' 'Apply stored rules in PL/SQL.' $orange
Add-Card $s 714 286 190 116 '04' 'Track' 'Link alerts to responders and actions.' $green
Add-Text $s 48 341 402 62 'Design principle: keep business rules in Oracle so every client uses the same logic.' 14 $muted $false | Out-Null

# 4. Dataset profile
$s = New-Slide '03 / Data' 'Real USGS data, with quality limits made visible' 4
Add-Metric $s 46 118 190 '835' 'records | 1990-2026' $teal
Add-Metric $s 250 118 190 '0' 'duplicate event IDs' $green
Add-Metric $s 454 118 190 '9' 'magnitude scales' $orange
Add-Metric $s 658 118 256 '3.2-6.8' 'observed magnitude range' $yellow
Add-Text $s 48 228 420 24 'DATA QUALITY SNAPSHOT' 11 $teal $true | Out-Null
Add-Text $s 48 263 400 20 '10 km default depth value' 13 $ink $true | Out-Null
Add-Rect $s 48 294 380 18 $lineColor $true | Out-Null
Add-Rect $s 48 294 325 18 $orange $true | Out-Null
Add-Text $s 440 291 105 22 '715 / 835  (85.6%)' 11 $orange $true | Out-Null
Add-Text $s 48 334 415 81 'Missing measurements are documented, not fabricated. Depth and magnitude type are treated as source-quality caveats when interpreting results.' 13 $muted $false | Out-Null
Add-Rect $s 520 230 394 190 $navy2 $true | Out-Null
Add-Text $s 544 251 330 20 'SOURCE & COLLECTION' 10 $cyan $true | Out-Null
Add-Text $s 544 285 337 112 'USGS ComCat / FDSN Event Web Service\nCSV snapshot collected 07 Dec 2026\nQuery: 800 km radius, M 2.5+, 1990-2026\nUSGS-authored data: U.S. public domain' 13 $white $false | Out-Null
Add-Text $s 48 452 860 22 'The catalogue is a broad regional sample; threshold outputs are for this academic prototype.' 11 $muted $false | Out-Null

# 5. Relational model diagram
$s = New-Slide '04 / Data design' 'Foreign-key relationships, with arrows' 5
Add-Text $s 48 101 860 20 'Arrowheads point parent -> child  |  Each parent has 0..many children' 10 $muted $true | Out-Null
Add-RelationArrow $s 235 161 345 133
Add-RelationArrow $s 145 240 345 305
Add-RelationArrow $s 550 145 650 222
Add-RelationArrow $s 755 180 650 220
Add-RelationArrow $s 835 200 835 310
Add-RelationArrow $s 550 330 650 270
Add-RelationArrow $s 745 305 570 390
Add-RelationArrow $s 235 392 440 425

Add-Card $s 55 135 180 105 'GEOGRAPHY' 'ZONE' 'PK zone_id' $teal
Add-Card $s 345 105 205 100 'OBSERVATION' 'SEISMIC_EVENT' 'PK event_id | FK zone_id' $cyan
Add-Card $s 650 205 190 100 'CASE' 'ALERT' 'PK alert_id | FK event, level, place?' $red
Add-Card $s 755 95 160 105 'REFERENCE' 'ALERT_LEVEL' 'PK level_id' $yellow
Add-Card $s 755 310 160 105 'RULES' 'ALERT_RULE' 'FK level_id' $orange
Add-Card $s 345 305 205 105 'PROTECTED PLACE' 'MONITORED_PLACE' 'PK place_id | FK zone_id' $green
Add-Card $s 55 350 180 105 'PEOPLE' 'RESPONDER' 'PK responder_id' $navy2
Add-Card $s 440 390 205 105 'RESPONSE' 'RESPONSE_ACTION' 'FK alert_id, responder_id' $teal

Add-Text $s 239 122 95 18 '1 : 0..*' 9 $muted $true 'Aptos' 2 | Out-Null
Add-Text $s 242 267 92 18 '1 : 0..*' 9 $muted $true 'Aptos' 2 | Out-Null
Add-Text $s 552 175 90 18 '1 : 0..*' 9 $muted $true 'Aptos' 2 | Out-Null
Add-Text $s 720 177 86 18 '1 : 0..*' 9 $muted $true 'Aptos' 2 | Out-Null
Add-Text $s 843 245 75 18 '1 : 0..*' 9 $muted $true 'Aptos' 2 | Out-Null
Add-Text $s 553 305 88 18 '1 : 0..*' 9 $muted $true 'Aptos' 2 | Out-Null
Add-Text $s 639 335 102 18 '1 : 0..*' 9 $muted $true 'Aptos' 2 | Out-Null
Add-Text $s 290 394 104 18 '1 : 0..*' 9 $muted $true 'Aptos' 2 | Out-Null
Add-Text $s 48 469 860 23 'Optional ALERT.nearest_place_id uses ON DELETE SET NULL; ALERT -> RESPONSE_ACTION uses ON DELETE CASCADE. EVENT_STAGING / audit tables have no FKs.' 9 $muted $false | Out-Null

# 6. Pipeline
$s = New-Slide '05 / Data pipeline' 'A traceable path from source CSV to dashboard' 6
$steps = @(
  @('01','USGS CSV','835 raw events',$teal),
  @('02','Profile','quality checks',$cyan),
  @('03','Staging','text-safe load',$orange),
  @('04','Clean','trim / validate',$yellow),
  @('05','Oracle','3NF tables',$green),
  @('06','Scheduler','hourly + daily',$red),
  @('07','Views','report queries',$teal),
  @('08','Streamlit','read-only UI',$cyan)
)
$x = 47
foreach ($step in $steps) {
  Add-Rect $s $x 177 98 126 $white $true $lineColor | Out-Null
  Add-Text $s ($x + 9) 189 80 20 $step[0] 10 $step[3] $true 'Aptos' 2 | Out-Null
  Add-Text $s ($x + 7) 221 84 27 $step[1] 13 $navy $true 'Aptos' 2 | Out-Null
  Add-Text $s ($x + 7) 258 84 34 $step[2] 9 $muted $false 'Aptos' 2 | Out-Null
  $x += 111
}
Add-Text $s 48 342 400 24 'TRANSACTIONAL INTEGRITY' 10 $teal $true | Out-Null
Add-Text $s 48 374 395 68 'Parent/reference data loads first. Foreign keys protect joins, while staging retains source values for conversion and validation.' 13 $muted $false | Out-Null
Add-Text $s 496 342 400 24 'REPRODUCIBLE EVIDENCE' 10 $teal $true | Out-Null
Add-Text $s 496 374 395 68 'SQL scripts, test outputs, raw SQL Trace, and formatted TKPROF reports are included with the project.' 13 $muted $false | Out-Null

# 7. Oracle implementation
$s = New-Slide '06 / Oracle implementation' 'Oracle holds the authoritative data and rules' 7
Add-Rect $s 48 122 385 310 $navy2 $true | Out-Null
Add-Text $s 74 148 330 23 'DATABASE ENVIRONMENT' 10 $cyan $true | Out-Null
Add-Text $s 74 190 320 46 'Oracle 19c  |  PDB' 21 $white $true | Out-Null
Add-Text $s 74 238 330 27 'b_20251ima127_israel_seismo_db' 13 $cyan $true | Out-Null
Add-Rect $s 74 281 323 1 '49647A' | Out-Null
Add-Text $s 74 304 315 93 '10 core tables\nNamed PK, FK, UNIQUE and CHECK constraints\nIndex and reporting-view scripts\nSeparate data, index and temp tablespaces' 13 $white $false | Out-Null
Add-Text $s 482 125 415 24 'VERIFIED DATA STATE' 10 $teal $true | Out-Null
Add-Metric $s 482 165 190 '836' 'EVENT_STAGING' $teal
Add-Metric $s 689 165 211 '836' 'SEISMIC_EVENT' $cyan
Add-Metric $s 482 270 190 '345' 'ALERT' $orange
Add-Metric $s 689 270 211 '4' 'VALID ALERT LEVELS' $green
Add-Text $s 482 388 412 49 'Observed in SQL*Plus after Phase VII replay and escalation. Streamlit reads VW_ALERT_REPORT and aggregate counts.' 12 $muted $false | Out-Null

# 8. PL/SQL classification
$s = New-Slide '07 / PL/SQL' 'Rules are data; processing stays close to the data' 8
Add-Rect $s 48 126 470 302 $white $true $lineColor | Out-Null
Add-Text $s 72 149 410 22 'PACKAGE: SEISMO_PKG' 11 $teal $true | Out-Null
Add-Text $s 72 190 410 190 'PROCESS_PENDING_EVENTS - validate and register staged rows\nSIMULATE_EVENT - replay a historical event\nCLASSIFY_ALERT - apply stored thresholds\nRECORD_RESPONSE / CLOSE_ALERT - manage response\nESCALATE_OLD_ALERTS - bulk escalation\n\nPackage and body compiled VALID in the PDB.' 12 $ink $false | Out-Null
Add-Text $s 555 126 340 22 'PROJECT RULE LADDER' 11 $teal $true | Out-Null
$ruleY = 166
$rules = @(
  @('RED','M 5.5-10.0','<=100 km depth / <=300 km',$red),
  @('ORANGE','M 5.0-5.4','<=100 km depth / <=250 km',$orange),
  @('YELLOW','M 4.5-4.9','<=100 km depth / <=200 km',$yellow),
  @('GREEN','M 0.0-4.4','<=100 km depth / <=150 km',$green)
)
foreach ($rule in $rules) {
  Add-Rect $s 555 $ruleY 340 52 $white $true $lineColor | Out-Null
  Add-Pill $s 568 ($ruleY + 13) 82 $rule[0] $rule[3]
  Add-Text $s 666 ($ruleY + 8) 110 18 $rule[1] 12 $navy $true | Out-Null
  Add-Text $s 666 ($ruleY + 27) 215 16 $rule[2] 9 $muted $false | Out-Null
  $ruleY += 61
}
Add-Text $s 555 423 340 31 'Academic thresholds only - not public warning guidance.' 10 $muted $false | Out-Null

# 9. Security and test results
$s = New-Slide '08 / Controls and testing' 'Constraints, triggers, and audit are demonstrated' 9
Add-Card $s 48 125 266 139 'INTEGRITY' 'Constraints' 'Tests cover NOT NULL, UNIQUE, CHECK, PK and FK rules. Cascade and SET NULL behavior are scripted.' $teal
Add-Card $s 347 125 266 139 'ACCESS RULE' 'Weekday / holiday' 'Trigger test attempted a protected write on a restricted day; Oracle raised ORA-20011.' $orange
Add-Card $s 646 125 266 139 'AUDITABILITY' 'Denied action log' 'Autonomous audit package retained denied attempts. Test run showed 7 DENIED log entries.' $red
Add-Rect $s 48 292 864 134 $navy2 $true | Out-Null
Add-Text $s 72 312 805 20 'TRACE EVIDENCE' 10 $cyan $true | Out-Null
Add-Text $s 72 347 805 54 'Range report: 16 rows for 2008 window  |  Raw trace + TKPROF included\nInvalid staged magnitude rejected with reason; rollback left no test row.' 14 $white $false | Out-Null
Add-Text $s 48 453 855 23 'Validation counts: 836 events, 345 alerts, 0 orphan alert/event or alert/level references.' 11 $muted $false | Out-Null

# 10. Streamlit dashboard
$s = New-Slide '09 / Innovation' 'The Streamlit dashboard makes the database legible' 10
Add-Rect $s 48 121 864 319 $white $true $lineColor | Out-Null
Add-Rect $s 48 121 864 44 $navy2 $true | Out-Null
Add-Text $s 70 134 440 18 'SEISMOWATCH KIVU  /  DASHBOARD PREVIEW' 10 $white $true | Out-Null
Add-Text $s 748 134 130 18 'Oracle | read-only' 9 $cyan $true 'Aptos' 3 | Out-Null
Add-Metric $s 70 183 150 '836' 'Registered events' $teal
Add-Metric $s 235 183 150 '836' 'Staged records' $cyan
Add-Metric $s 400 183 150 '345' 'Alerts in view' $orange
Add-Metric $s 565 183 150 '345' 'Active alerts' $red
Add-Metric $s 730 183 150 '52' 'Orange / Red' $yellow
Add-Text $s 70 296 340 20 'ALERT MIX (verified counts)' 9 $muted $true | Out-Null
$mix = @(@('Yellow',162,$yellow),@('Green',131,$green),@('Orange',37,$orange),@('Red',15,$red))
$barY = 325
foreach ($m in $mix) {
  Add-Text $s 70 $barY 62 16 $m[0] 9 $ink $true | Out-Null
  Add-Rect $s 139 $barY 201 12 $lineColor $true | Out-Null
  $barW = [Math]::Max(8, [double]$m[1] / 162 * 201)
  Add-Rect $s 139 $barY $barW 12 $m[2] $true | Out-Null
  Add-Text $s 350 ($barY - 2) 44 17 ([string]$m[1]) 9 $muted $true | Out-Null
  $barY += 25
}
Add-Text $s 460 294 400 20 'FILTER + REVIEW' 9 $muted $true | Out-Null
Add-Text $s 460 327 391 79 'Filter by event date, alert level, status, and zone. Review event time, magnitude, depth, nearest place, distance, and alert status in the result table.' 13 $ink $false | Out-Null
Add-Text $s 48 458 860 23 'Live app: http://localhost:8501  |  Refresh cache: 30 seconds  |  Application: innovation/app.py' 10 $muted $false | Out-Null

# 11. Results
$s = New-Slide '10 / Results' 'What is working - and what the evidence says' 11
Add-Metric $s 48 123 195 '836' 'staged rows (1 replay)' $teal
Add-Metric $s 257 123 195 '836' 'registered events' $cyan
Add-Metric $s 466 123 195 '345' 'classified alerts' $orange
Add-Metric $s 675 123 237 '7' 'denied actions audited' $red
Add-Card $s 48 240 408 177 'DELIVERED' 'End-to-end prototype' 'USGS CSV -> staging -> clean/load -> relational tables -> PL/SQL rules -> reporting views -> Streamlit. SQL*Plus connection and dashboard data were verified against the PDB.' $green
Add-Card $s 485 240 427 177 'INTERPRETATION' 'Escalation is not response' 'The daily job moved 344 unanswered, aged alerts to IN_PROGRESS; one replay alert remains OPEN. No human response actions are recorded. This demonstrates automated escalation, not a completed responder workflow.' $orange
Add-Text $s 48 447 860 30 'A defensible submission reports both working capabilities and the boundaries of current evidence.' 12 $navy $true | Out-Null

# 12. Limitations and future work
$s = New-Slide '11 / Limitations and next steps' 'A prototype is a foundation, not a warning authority' 12
Add-Text $s 48 125 390 20 'KNOWN LIMITATIONS' 11 $orange $true | Out-Null
Add-Text $s 48 163 390 212 '- 85.6% of source records carry the USGS default depth of 10 km.\n- Source snapshot uses an 800 km radius, broader than a local Kivu-only deployment.\n- Project alert thresholds are illustrative, not calibrated for public safety.\n- 344 alerts are IN_PROGRESS; the synthetic replay alert remains OPEN.\n- Hourly and daily Scheduler jobs are enabled; the daily recurrence is pending.' 13 $ink $false | Out-Null
Add-Rect $s 481 128 2 298 $lineColor | Out-Null
Add-Text $s 522 125 385 20 'NEXT ITERATION' 11 $teal $true | Out-Null
Add-Card $s 522 161 174 109 '01' 'Operational access' 'Separate least-privilege app and responder accounts.' $teal
Add-Card $s 711 161 195 109 '02' 'Workflow tests' 'Demonstrate acknowledgement and closure on allowed days.' $cyan
Add-Card $s 522 286 174 109 '03' 'Monitor recurrence' 'Review the next timed job run and scheduler failure logs.' $orange
Add-Card $s 711 286 195 109 '04' 'Improve evidence' 'Restrict study area; add timestamps and screenshots.' $green

# 13. Presentation/demo sequence
$s = New-Slide '12 / Defence walkthrough' 'A clear 3-minute demonstration sequence' 13
$demo = @(
  @('01','Start with the problem','Explain why event catalogues need local case tracking.'),
  @('02','Show the data model','Point to event -> alert -> response, with zone and level references.'),
  @('03','Prove the database state','Show 836 events (835 source + replay), 345 alerts, and scheduler run history.'),
  @('04','Open the dashboard','Filter levels/zones and explain the 836 / 345 / 52 KPI cards.'),
  @('05','Show the control','Present ORA-20011 and the retained audit record; explain that writes were denied.'),
  @('06','Close with limits','Call out 10 km depth prevalence and illustrative alert rules.')
)
$y = 122
foreach ($d in $demo) {
  Add-Rect $s 48 $y 56 48 $navy2 $true | Out-Null
  Add-Text $s 48 ($y + 14) 56 20 $d[0] 12 $cyan $true 'Aptos' 2 | Out-Null
  Add-Text $s 125 ($y + 3) 260 22 $d[1] 14 $navy $true | Out-Null
  Add-Text $s 396 ($y + 3) 502 36 $d[2] 12 $muted $false | Out-Null
  $y += 61
}
Add-Text $s 48 488 855 18 'Keep the safety statement explicit: SeismoWatch is an academic database prototype, not an official alert service.' 10 $red $true | Out-Null

# 14. Conclusion & references
$s = New-Slide '13 / Conclusion' 'A complete database prototype, presented honestly' 14
Add-Rect $s 48 122 864 115 $navy2 $true | Out-Null
Add-Text $s 75 145 802 30 'SeismoWatch Kivu links regional earthquake data to transparent rules and traceable local response records.' 20 $white $true | Out-Null
Add-Text $s 75 188 802 24 'Oracle PL/SQL + relational design + security auditing + Python loader + Streamlit dashboard' 12 $cyan $false | Out-Null
Add-Text $s 48 271 390 20 'KEY REFERENCES' 10 $teal $true | Out-Null
Add-Text $s 48 307 410 129 'U.S. Geological Survey. FDSN Event Web Service.\nearthquake.usgs.gov/fdsnws/event/1/\n\nDelvaux et al. (2017). Seismic hazard assessment of the Kivu rift segment. Journal of African Earth Sciences, 134, 831-855.' 11 $ink $false | Out-Null
Add-Text $s 493 271 410 20 'IMPLEMENTATION REFERENCES' 10 $teal $true | Out-Null
Add-Text $s 493 307 410 120 'Oracle Database Documentation: PL/SQL, SQL Trace, and TKPROF.\n\nProject artefacts: README, data card, ERD, SQL scripts, test outputs, trace reports, and innovation dashboard.' 11 $ink $false | Out-Null
Add-Text $s 48 459 860 19 'Thank you  |  Questions' 18 $navy $true | Out-Null

$pres.SaveAs($pptxPath)
$pres.SaveAs($pdfPath, 32)
$pres.Close()
$ppt.Quit()
[System.Runtime.Interopservices.Marshal]::ReleaseComObject($pres) | Out-Null
[System.Runtime.Interopservices.Marshal]::ReleaseComObject($ppt) | Out-Null
Write-Output "Created $pptxPath"
Write-Output "Created $pdfPath"
