param([string]$AssetFolder = '')

# Backward-compatible entry point. This prepares slide images, narration audio,
# and the browser recorder page. To create the MP4, open the printed record.html
# file in Edge and click the on-page recording button.
$prepareScript = Join-Path $PSScriptRoot 'prepare_demo_video.ps1'
if (-not (Test-Path -LiteralPath $prepareScript)) { throw "Preparation script not found: $prepareScript" }
if ($AssetFolder) { & $prepareScript -AssetFolder $AssetFolder } else { & $prepareScript }