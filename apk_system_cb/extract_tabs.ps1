$source = "d:\proyectos_2026\sistema_credito_cb\apk_system_cb\lib\features\dashboard\presentation\dashboard_screen.dart"
$mobile = "d:\proyectos_2026\sistema_credito_cb\apk_system_cb\lib\features\dashboard\presentation\dashboard_tabs_mobile.dart"
$tablet = "d:\proyectos_2026\sistema_credito_cb\apk_system_cb\lib\features\dashboard\presentation\dashboard_tabs_tablet.dart"

$lines = Get-Content $source -Encoding UTF8

# Mobile
$mobileContent = "part of 'dashboard_screen.dart';`n`n"
$mobileContent += ($lines[3224..3239] -join "`n") + "`n`n"
$mobileContent += ($lines[3242..3269] -join "`n") + "`n`n"
$mobileContent += ($lines[3279..3717] -join "`n") + "`n`n"
$mobileContent += ($lines[3719..3983] -join "`n") + "`n`n"
$mobileContent += ($lines[3986..4225] -join "`n") + "`n`n"
$mobileContent += ($lines[5447..5513] -join "`n") + "`n`n"
$mobileContent += ($lines[5515..5527] -join "`n") + "`n`n"
Set-Content -Path $mobile -Value $mobileContent -Encoding UTF8

# Tablet
$tabletContent = "part of 'dashboard_screen.dart';`n`n"
$tabletContent += ($lines[1766..1871] -join "`n") + "`n`n"
$tabletContent += ($lines[1873..1946] -join "`n") + "`n`n"
$tabletContent += ($lines[1948..1992] -join "`n") + "`n`n"
$tabletContent += ($lines[1994..2021] -join "`n") + "`n`n"
$tabletContent += ($lines[2023..2066] -join "`n") + "`n`n"
$tabletContent += ($lines[2068..2084] -join "`n") + "`n`n"
$tabletContent += ($lines[2085..2134] -join "`n") + "`n`n"
$tabletContent += ($lines[2666..2907] -join "`n") + "`n`n"
$tabletContent += ($lines[2909..3133] -join "`n") + "`n`n"
$tabletContent += ($lines[3135..3207] -join "`n") + "`n`n"
$tabletContent += ($lines[3209..3221] -join "`n") + "`n`n"
Set-Content -Path $tablet -Value $tabletContent -Encoding UTF8
