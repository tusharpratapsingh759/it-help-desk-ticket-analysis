param(
    [string]$PresentationPath = (Join-Path (Split-Path -Parent $PSScriptRoot) 'IT_Helpdesk_Project_Presentation.pptx'),
    [string]$NarrationJsonPath = (Join-Path $PSScriptRoot 'narration.json'),
    [string]$AssetFolder = ''
)

$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $PresentationPath)) { throw "Presentation not found: $PresentationPath" }
if (-not (Test-Path -LiteralPath $NarrationJsonPath)) { throw "Narration file not found: $NarrationJsonPath" }
if (-not $AssetFolder) { $AssetFolder = Join-Path $env:TEMP ("IT_Helpdesk_Demo_" + [Guid]::NewGuid().ToString('N')) }
if (Test-Path -LiteralPath $AssetFolder) { throw "Build folder already exists. Choose a new path: $AssetFolder" }
$slideFolder = Join-Path $AssetFolder 'slides'
$audioFolder = Join-Path $AssetFolder 'audio'
New-Item -ItemType Directory -Path $slideFolder,$audioFolder | Out-Null
$narration = ConvertFrom-Json -InputObject (Get-Content -LiteralPath $NarrationJsonPath -Raw)
if ($narration.Count -ne 10) { throw "Expected 10 narration sections, found $($narration.Count)." }

$ppt = $null
$presentation = $null
try {
    $ppt = New-Object -ComObject PowerPoint.Application
    $ppt.Visible = -1
    try { $ppt.WindowState = 2 } catch { }
    $presentation = $ppt.Presentations.Open($PresentationPath, -1, -1, 0)
    if ($presentation.Slides.Count -ne $narration.Count) { throw "Presentation has $($presentation.Slides.Count) slides, expected $($narration.Count)." }
    for ($i = 1; $i -le $presentation.Slides.Count; $i++) {
        $slidePath = Join-Path $slideFolder ('slide_{0:D2}.png' -f $i)
        $presentation.Slides.Item($i).Export($slidePath, 'PNG', 1920, 1080)
        if (-not (Test-Path -LiteralPath $slidePath)) { throw "PowerPoint did not export slide $i." }
    }
}
finally {
    if ($presentation) { try { $presentation.Close() } catch { } }
    if ($ppt) { try { $ppt.Quit() } catch { } }
    if ($presentation) { [void][Runtime.InteropServices.Marshal]::ReleaseComObject($presentation) }
    if ($ppt) { [void][Runtime.InteropServices.Marshal]::ReleaseComObject($ppt) }
    [GC]::Collect()
    [GC]::WaitForPendingFinalizers()
}

Add-Type -AssemblyName System.Speech
$synth = [System.Speech.Synthesis.SpeechSynthesizer]::new()
try { $synth.SelectVoice('Microsoft Zira Desktop') } catch { }
$synth.Rate = -1
$synth.Volume = 100
$timings = @()
foreach ($item in $narration) {
    $audioPath = Join-Path $audioFolder ('slide_{0:D2}.wav' -f [int]$item.slide)
    $synth.SetOutputToWaveFile($audioPath)
    $synth.Speak([string]$item.text)
    $synth.SetOutputToNull()
    $bytes = [IO.File]::ReadAllBytes($audioPath)
    $offset = 12
    $byteRate = 0
    $dataBytes = 0
    while ($offset + 8 -le $bytes.Length) {
        $chunk = [Text.Encoding]::ASCII.GetString($bytes, $offset, 4)
        $chunkSize = [BitConverter]::ToUInt32($bytes, $offset + 4)
        if ($chunk -eq 'fmt ' -and $chunkSize -ge 16) { $byteRate = [BitConverter]::ToUInt32($bytes, $offset + 16) }
        if ($chunk -eq 'data') { $dataBytes = $chunkSize; break }
        $offset += 8 + [int]$chunkSize
        if ($chunkSize % 2) { $offset++ }
    }
    if ($byteRate -le 0 -or $dataBytes -le 0) { throw "Could not read audio timing from $audioPath" }
    $timings += [PSCustomObject]@{ slide = [int]$item.slide; title = [string]$item.title; seconds = [Math]::Round(($dataBytes / $byteRate), 2) }
}
$synth.Dispose()

$playerData = @()
foreach ($item in $narration) {
    $playerData += [PSCustomObject]@{ title = [string]$item.title; slide = ('slides/slide_{0:D2}.png' -f [int]$item.slide); audio = ('audio/slide_{0:D2}.wav' -f [int]$item.slide) }
}
$playerJson = ConvertTo-Json -InputObject $playerData -Depth 4 -Compress
$html = @"
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>IT Help-Desk Ticket Analysis — narrated walkthrough</title>
<style>
*{box-sizing:border-box}html,body{margin:0;width:100%;height:100%;overflow:hidden;background:#08111f;color:#f4f7fb;font-family:Segoe UI,Arial,sans-serif}#stage{width:100vw;height:100vh;display:grid;place-items:center}#slide{max-width:100vw;max-height:100vh;width:100vw;height:100vh;object-fit:contain;background:#08111f}#overlay{position:fixed;inset:0;display:grid;place-items:center;background:#08111fbb}#start{border:1px solid #9db7cf;background:#12324a;color:white;border-radius:12px;padding:18px 28px;font-size:24px;cursor:pointer}#start:hover{background:#1b526d}#meta{position:fixed;left:22px;right:22px;bottom:14px;display:flex;justify-content:space-between;align-items:center;color:#d7e3ef;text-shadow:0 1px 4px #000;font-size:16px;opacity:.92}#bar{position:fixed;left:0;bottom:0;height:5px;width:0;background:#47c7c2;transition:width .3s linear}#audio{display:none}
</style>
</head>
<body>
<div id="stage"><img id="slide" alt="Project presentation slide"></div>
<div id="overlay"><button id="start">Play narrated walkthrough</button></div>
<div id="meta"><span id="label">IT Help-Desk Ticket Analysis</span><span id="count">Ready</span></div><div id="bar"></div><audio id="audio" preload="auto"></audio>
<script>
const slides = __SLIDES__;
const pauseMs = 1200;
let current = -1;
const img = document.getElementById('slide');
const audio = document.getElementById('audio');
const overlay = document.getElementById('overlay');
const count = document.getElementById('count');
const label = document.getElementById('label');
const bar = document.getElementById('bar');
function playNext(i){
  if(i>=slides.length){count.textContent='Complete';label.textContent='Thank you';return;}
  current=i;img.src=slides[i].slide;img.alt='Slide '+(i+1)+': '+slides[i].title;label.textContent=slides[i].title;count.textContent=(i+1)+' / '+slides.length;bar.style.width=((i+1)/slides.length*100)+'%';
  audio.src=slides[i].audio;audio.onended=()=>setTimeout(()=>playNext(i+1),pauseMs);audio.play().catch(()=>{count.textContent='Audio blocked — click Play to begin';overlay.style.display='grid';});
}
document.getElementById('start').addEventListener('click',()=>{overlay.style.display='none';if(document.documentElement.requestFullscreen){document.documentElement.requestFullscreen().catch(()=>{});}playNext(0);});
</script>
</body>
</html>
"@
$html = $html.Replace('__SLIDES__', $playerJson)
$playerPath = Join-Path $AssetFolder 'index.html'
Set-Content -LiteralPath $playerPath -Value $html -Encoding utf8

$recordSlides = @()
foreach ($item in $narration) {
    $slidePath = Join-Path $slideFolder ('slide_{0:D2}.png' -f [int]$item.slide)
    $imageBase64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes($slidePath))
    $recordSlides += [PSCustomObject]@{ title = [string]$item.title; image = ('data:image/png;base64,' + $imageBase64); audio = ('audio/slide_{0:D2}.wav' -f [int]$item.slide) }
}
$recordJson = ConvertTo-Json -InputObject $recordSlides -Depth 4 -Compress
$recordHtml = @"
<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>IT Help-Desk Ticket Analysis - Video Recorder</title>
<style>
*{box-sizing:border-box}html,body{margin:0;width:100%;height:100%;overflow:hidden;background:#08111f;color:#f4f7fb;font-family:Segoe UI,Arial,sans-serif}body{display:grid;place-items:center}canvas{width:min(100vw,177.78vh);height:min(100vh,56.25vw);background:#08111f}#panel{position:fixed;inset:0;display:grid;place-content:center;justify-items:center;gap:18px;background:#08111fe8;text-align:center;padding:30px}#start{border:1px solid #9db7cf;background:#12324a;color:white;border-radius:12px;padding:18px 28px;font-size:24px;cursor:pointer}#start:disabled{opacity:.55}#status{font-size:17px;color:#c9d7e4}#audio{display:none}
</style></head><body>
<canvas id="screen" width="1280" height="720" aria-label="Project presentation video"></canvas>
<div id="panel"><button id="start">Record and play walkthrough</button><div id="status">This creates a narrated presentation video. It is not a live recording of Power BI clicks.</div></div>
<audio id="audio" preload="auto"></audio>
<script>
const slides = __SLIDES__;
const pauseMs = 1200;
const canvas=document.getElementById('screen');
const ctx=canvas.getContext('2d');
const audio=document.getElementById('audio');
const panel=document.getElementById('panel');
const start=document.getElementById('start');
const status=document.getElementById('status');
let recorder=null, chunks=[], index=0, audioContext=null;
const loadedImages=slides.map(s=>{const i=new Image();i.src=s.image;return i;});
function draw(i){ctx.fillStyle='#08111f';ctx.fillRect(0,0,canvas.width,canvas.height);ctx.drawImage(loadedImages[i],0,0,canvas.width,canvas.height);}
const supported=['video/mp4;codecs=avc1.42E01E,mp4a.40.2','video/webm;codecs=vp9,opus','video/webm;codecs=vp8,opus','video/webm'].find(t=>MediaRecorder.isTypeSupported(t));
if(!supported){status.textContent='This browser does not expose a supported local video encoder.';start.disabled=true;} else {status.textContent='Ready to create a 720p narrated video. Recorder: '+supported;}
function nextSlide(i){
 if(i>=slides.length){status.textContent='Narration finished. Finalizing the video…';recorder.stop();return;}
 index=i;draw(i);status.textContent='Recording slide '+(i+1)+' of '+slides.length+': '+slides[i].title;
 audio.src=slides[i].audio;audio.onended=()=>setTimeout(()=>nextSlide(i+1),pauseMs);audio.play().catch(e=>{status.textContent='Audio playback failed: '+e.message;if(recorder&&recorder.state==='recording')recorder.stop();});
}
start.addEventListener('click',async()=>{
 if(!supported)return;
 start.disabled=true;
 try {
   await audioContext?.resume();
   if(!audioContext){
     audioContext=new AudioContext();
     const source=audioContext.createMediaElementSource(audio);
     const destination=audioContext.createMediaStreamDestination();
     source.connect(destination);source.connect(audioContext.destination);
     const stream=canvas.captureStream(30);
     stream.addTrack(destination.stream.getAudioTracks()[0]);
     if(stream.getAudioTracks().length<1)throw new Error('No narration audio track is available.');
     recorder=new MediaRecorder(stream,{mimeType:supported,videoBitsPerSecond:2800000,audioBitsPerSecond:128000});
     recorder.ondataavailable=e=>{if(e.data&&e.data.size)chunks.push(e.data);};
     recorder.onstop=()=>{
       const blob=new Blob(chunks,{type:supported});const url=URL.createObjectURL(blob);
       const ext=supported.includes('mp4')?'mp4':'webm';const a=document.createElement('a');
       a.href=url;a.download='IT_Helpdesk_Project_Walkthrough.'+ext;a.click();
       status.textContent='Recording complete: '+(blob.size/1048576).toFixed(1)+' MB ('+supported+'). Save the downloaded file to the project demo folder.';
       start.textContent='Recording complete';panel.style.display='grid';setTimeout(()=>URL.revokeObjectURL(url),60000);
     };
   }
   await audioContext.resume();
   draw(0);chunks=[];recorder.start(1000);panel.style.display='none';index=0;nextSlide(0);
 } catch(e){status.textContent='Could not start recording: '+e.message;panel.style.display='grid';start.disabled=false;}
});
Promise.all(loadedImages.map(i=>new Promise((resolve,reject)=>{i.onload=resolve;i.onerror=reject;}))).then(()=>draw(0)).catch(()=>{status.textContent='A slide image could not be loaded.';});
</script></body></html>
"@
$recordHtml = $recordHtml.Replace('__SLIDES__', $recordJson)
$recordPage = Join-Path $AssetFolder 'record.html'
Set-Content -LiteralPath $recordPage -Value $recordHtml -Encoding utf8

$report = [PSCustomObject]@{ Voice = 'Microsoft Zira Desktop, Windows text-to-speech'; Presentation = $PresentationPath; Slides = $timings; ApproximateNarrationSeconds = [Math]::Round(($timings | Measure-Object -Property seconds -Sum).Sum,1); BrowserPlayer = $playerPath; BrowserRecorder = $recordPage; Note = 'Local narrated presentation video; not a live recording of Power BI interactions.' }
$reportPath = Join-Path $AssetFolder 'build_report.json'
$report | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $reportPath -Encoding utf8
Write-Output "Player ready: $playerPath"
Write-Output "Narration duration: $($report.ApproximateNarrationSeconds) seconds, plus slide pauses."
Write-Output "Slide images: $slideFolder"
Write-Output "Audio: $audioFolder"
Write-Output "Browser recorder ready: $recordPage"
