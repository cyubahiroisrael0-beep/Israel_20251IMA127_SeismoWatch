$ErrorActionPreference = 'Stop'
$outDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$erdPath = Join-Path $outDir 'erd.png'
$processDir = Join-Path (Split-Path -Parent $outDir) 'business_process'
New-Item -ItemType Directory -Force -Path $processDir | Out-Null
$processPath = Join-Path $processDir 'business_process.png'

$ppt = New-Object -ComObject PowerPoint.Application
$ppt.Visible = -1
$pres = $ppt.Presentations.Add()
$pres.PageSetup.SlideSize = 16
$pres.PageSetup.SlideWidth = 1600
$pres.PageSetup.SlideHeight = 1200

$navy = '10243A'
$navy2 = '183651'
$teal = '12A89D'
$cyan = '6BD6CD'
$orange = 'E9994D'
$red = 'D95D5D'
$green = '4DAE8B'
$yellow = 'D7B643'
$paper = 'F4F7FA'
$white = 'FFFFFF'
$ink = '20364A'
$muted = '63788C'
$lineColor = 'D5E0E8'

function Get-Rgb([string]$hex) {
  $r = [Convert]::ToInt32($hex.Substring(0, 2), 16)
  $g = [Convert]::ToInt32($hex.Substring(2, 2), 16)
  $b = [Convert]::ToInt32($hex.Substring(4, 2), 16)
  return ($r + ($g -shl 8) + ($b -shl 16))
}

function Add-Rect($slide, [double]$x, [double]$y, [double]$w, [double]$h,
                  [string]$fill, [string]$stroke = '', [bool]$rounded = $true) {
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

function Add-Text($slide, [double]$x, [double]$y, [double]$w, [double]$h,
                  [string]$text, [double]$size, [string]$color,
                  [bool]$bold = $false, [int]$align = 1) {
  $shape = $slide.Shapes.AddTextbox(1, $x, $y, $w, $h)
  $shape.Fill.Visible = 0
  $shape.Line.Visible = 0
  $shape.TextFrame.MarginLeft = 0
  $shape.TextFrame.MarginRight = 0
  $shape.TextFrame.MarginTop = 0
  $shape.TextFrame.MarginBottom = 0
  $shape.TextFrame.WordWrap = -1
  $shape.TextFrame.AutoSize = 0
  $shape.TextFrame.VerticalAnchor = 1
  $range = $shape.TextFrame.TextRange
  $range.Text = $text
  $range.Font.Name = 'Aptos'
  $range.Font.Size = $size
  $range.Font.Bold = $bold
  $range.Font.Color.RGB = Get-Rgb $color
  $range.ParagraphFormat.Alignment = $align
  return $shape
}

function Add-Arrow($slide, [double]$x1, [double]$y1, [double]$x2, [double]$y2,
                   [string]$color = $teal) {
  $line = $slide.Shapes.AddLine($x1, $y1, $x2, $y2)
  $line.Line.ForeColor.RGB = Get-Rgb $color
  $line.Line.Weight = 2.25
  $line.Line.EndArrowheadStyle = 3
}

function Add-Label($slide, [double]$x, [double]$y, [double]$w, [string]$text,
                   [string]$color = $muted) {
  Add-Rect $slide $x $y $w 34 $white $lineColor | Out-Null
  Add-Text $slide ($x + 5) ($y + 7) ($w - 10) 22 $text 11 $color $true 2 | Out-Null
}

function Add-Entity($slide, [double]$x, [double]$y, [double]$w, [double]$h,
                    [string]$title, [string]$body, [string]$accent = $teal) {
  Add-Rect $slide $x $y $w $h $white $lineColor | Out-Null
  Add-Rect $slide $x $y $w 34 $accent '' $true | Out-Null
  Add-Text $slide ($x + 12) ($y + 7) ($w - 24) 23 $title 15 $white $true | Out-Null
  Add-Text $slide ($x + 14) ($y + 45) ($w - 28) ($h - 54) $body 11 $ink $false | Out-Null
}

function New-DiagramSlide([double]$width, [double]$height, [string]$title, [string]$subtitle) {
  $slide = $pres.Slides.Add($pres.Slides.Count + 1, 12)
  $slide.FollowMasterBackground = 0
  $slide.Background.Fill.ForeColor.RGB = Get-Rgb $paper
  Add-Rect $slide 0 0 $width 9 $teal '' $false | Out-Null
  Add-Text $slide 56 34 ($width - 112) 48 $title 29 $navy $true | Out-Null
  Add-Text $slide 58 86 ($width - 116) 29 $subtitle 14 $muted $false | Out-Null
  return $slide
}

try {
  # ERD with explicit parent-to-child arrows and FK optionality.
  $pres.PageSetup.SlideWidth = 1500
  $pres.PageSetup.SlideHeight = 1180
  $s = New-DiagramSlide 1500 1180 'SeismoWatch Kivu | Entity relationship diagram' `
    'Foreign-key relationships from database/ddl/02_constraints.sql; arrowheads point from parent to child.'

  Add-Entity $s 60 175 300 135 'ZONE' "PK zone_id`nUQ zone_name`ncountry_code, bounding box" $teal
  Add-Entity $s 470 155 350 165 'SEISMIC_EVENT' "PK event_id | UQ usgs_event_id`nFK zone_id`nevent_time, coordinates, depth, magnitude" $cyan
  Add-Entity $s 60 500 300 140 'MONITORED_PLACE' "PK place_id`nFK zone_id`nplace_name, latitude, longitude" $green
  Add-Entity $s 1070 155 280 130 'ALERT_LEVEL' "PK level_id`nUQ level_name, severity_rank" $yellow
  Add-Entity $s 1070 650 280 135 'ALERT_RULE' "PK rule_id`nFK level_id`nmagnitude, depth and distance limits" $orange
  Add-Entity $s 860 420 330 180 'ALERT' "PK alert_id`nFK event_id, level_id`nFK nearest_place_id (nullable)`ndistance, status, timestamps" $red
  Add-Entity $s 60 795 300 125 'RESPONDER' "PK responder_id`nUQ responder_name`norganization, role_title" $navy2
  Add-Entity $s 470 775 350 140 'RESPONSE_ACTION' "PK action_id`nFK alert_id, responder_id`naction_type, action_time, notes" $teal

  Add-Arrow $s 360 238 470 238
  Add-Label $s 370 329 185 '1 zone : 0..* events'
  Add-Arrow $s 210 310 210 500
  Add-Label $s 218 376 190 '1 zone : 0..* places'
  Add-Arrow $s 820 280 860 445
  Add-Label $s 590 346 200 '1 event : 0..* alerts'
  Add-Arrow $s 1110 285 1110 420
  Add-Label $s 1123 330 210 '1 level : 0..* alerts'
  Add-Arrow $s 1300 285 1300 650
  Add-Label $s 1308 452 170 '1 level : 0..* rules'
  Add-Arrow $s 360 565 860 525
  Add-Label $s 445 590 305 '1 place : 0..* alerts; alert FK nullable'
  Add-Arrow $s 920 600 810 775
  Add-Label $s 535 690 250 '1 alert : 0..* actions; CASCADE'
  Add-Arrow $s 360 855 470 855
  Add-Label $s 370 740 225 '1 responder : 0..* actions'

  Add-Text $s 60 938 1380 25 'Independent / infrastructure tables (no foreign keys)' 14 $navy $true | Out-Null
  Add-Entity $s 60 975 300 105 'EVENT_STAGING' 'PK staging_id | raw landing rows' $muted
  Add-Entity $s 410 975 300 105 'AUDIT_LOG' 'PK audit_id | change-history structure' $muted
  Add-Entity $s 760 975 300 105 'HOLIDAYS' 'PK holiday_id | security calendar' $muted
  Add-Entity $s 1110 975 330 105 'SECURITY_ACTION_LOG' 'PK log_id | allowed / denied attempts' $muted
  Add-Text $s 60 1096 1380 28 'Other FK actions: MONITORED_PLACE -> ALERT uses ON DELETE SET NULL. ALERT -> RESPONSE_ACTION uses ON DELETE CASCADE. Unspecified FK deletes use Oracle default NO ACTION.' 11 $muted $false | Out-Null
  Add-Text $s 60 1130 1380 25 'Each child FK is mandatory unless marked nullable. A parent can have zero or many child rows.' 11 $muted $false | Out-Null
  $s.Export($erdPath, 'PNG', 1800, 1416)

  # Business process from the staged loader through the scheduled jobs and dashboard.
  $pres.PageSetup.SlideWidth = 1600
  $pres.PageSetup.SlideHeight = 1000
  $s = New-DiagramSlide 1600 1000 'SeismoWatch Kivu | Business process' `
    'Implemented data path and response workflow; scheduler installation and live replay results are distinguished.'

  $topY = 160
  Add-Entity $s 85 $topY 320 160 '1  USGS COMCAT' "CSV snapshot`n835 source records`nBroad regional sample" $navy2
  Add-Entity $s 455 $topY 320 160 '2  INGEST' "On-demand Python loader`nSQL*Plus load for bulk data`nNo business rules here" $teal
  Add-Entity $s 825 $topY 320 160 '3  EVENT_STAGING' "Raw values held as text`nSource rows retained for`ncleaning and conversion" $cyan
  Add-Entity $s 1195 $topY 320 160 '4  CLEAN + VALIDATE' "Scheduled row validation`nInvalid values -> REJECTED`nReason retained on staging row" $orange
  Add-Arrow $s 405 240 455 240
  Add-Arrow $s 775 240 825 240
  Add-Arrow $s 1145 240 1195 240

  Add-Entity $s 1260 505 240 165 '5  REGISTER EVENT' "Map source country to zone`nConvert values; insert event`nHourly Scheduler job" $green
  Add-Entity $s 970 505 240 165 '6  CLASSIFY' "Nearest monitored place`nGreat-circle distance`nMatch ALERT_RULE thresholds" $yellow
  Add-Entity $s 680 505 240 165 '7  OPEN ALERT' "Create eligible ALERT row`nStore level / place / distance`nInitial status: OPEN" $red
  Add-Entity $s 390 505 240 165 '8  RESPOND' "Responder action recorded`nClose requires an action`nDaily: escalate after 24 hours" $navy2
  Add-Entity $s 100 505 240 165 '9  MONITOR' "Read-only Streamlit app`nReport view, KPIs, filters`nNo alert dispatch or writes" $teal

  Add-Arrow $s 1380 320 1380 505
  Add-Label $s 1390 387 100 'valid rows' $green
  Add-Arrow $s 1270 320 1270 410 $red
  Add-Arrow $s 1270 410 1190 410 $red
  Add-Entity $s 965 370 225 82 'EXCEPTION PATH' "Bad conversion -> REJECTED; duplicate source IDs removed from staging." $red

  Add-Arrow $s 1260 587 1210 587
  Add-Label $s 1195 680 155 'event + measures'
  Add-Arrow $s 970 587 920 587
  Add-Label $s 925 680 160 'matching rule'
  Add-Arrow $s 680 587 630 587
  Add-Label $s 632 680 160 'eligible alert'
  Add-Arrow $s 390 587 340 587
  Add-Label $s 342 680 170 'read-only query'

  Add-Rect $s 85 730 1415 155 $white $lineColor | Out-Null
  Add-Text $s 110 750 650 25 'IMPLEMENTED AND VERIFIED' 13 $teal $true | Out-Null
  Add-Text $s 110 786 650 75 '835 source rows loaded; replay created 1 Red OPEN alert. Invalid magnitude was rejected with a reason; the test transaction was rolled back.' 14 $ink $false | Out-Null
  Add-Text $s 825 750 635 25 'IMPORTANT LIMITS' 13 $orange $true | Out-Null
  Add-Text $s 825 786 635 75 'Hourly job succeeded; daily invocation moved 344 unanswered alerts to IN_PROGRESS. Next timed daily run is pending. Manual weekday writes remain denied.' 13 $ink $false | Out-Null
  Add-Text $s 85 915 1415 28 'Project alert rules are for academic demonstration and are not an official earthquake warning service.' 12 $muted $false | Out-Null
  $s.Export($processPath, 'PNG', 1800, 1125)
}
finally {
  if ($null -ne $pres) { $pres.Close() }
  if ($null -ne $ppt) { $ppt.Quit() }
}
