# Demo Video Build and Validation Report

**Build date:** 13 December 2026  
**Artifact:** `FINAL_SUBMISSION/demo/IT_Helpdesk_Project_Walkthrough.mp4`  
**File size:** 5,482,659 bytes (about 5.23 MiB)  
**Duration:** 5 minutes 27 seconds (327.381 seconds in the MP4 container; Edge displayed 5:27)  
**Encoding reported by the recorder:** MP4, H.264 video (`avc1`) and AAC audio (`mp4a.40.2`)  
**Content:** Ten slides from the prepared project presentation, with locally synthesized Microsoft Zira narration.

## Checks actually performed

- The recording page completed all ten slides and reported `Recording complete: 5.2 MB` with MP4 video/audio codecs.
- The finished file was copied from the browser download into this folder and opened in Microsoft Edge.
- Edge played the saved MP4 and displayed `0:01 / 5:27`; the title slide was visible.
- The same downloaded artifact was copied to the Codex output folder for delivery.

## Scope and limitations

This is a narrated presentation video, not a live screen capture of the Power BI report. It does not show interactive slicer or drill-down actions, nor does it claim Oracle KPI results. The narration states that the Oracle ticket import and cross-tool reconciliation remain incomplete. The SLA calculation is explicitly presented as an assumption-based example.

## Rebuild materials

`narration.json` contains the ten spoken sections. `prepare_demo_video.ps1` exports the presentation slides, synthesizes WAV narration with Windows speech, and writes a local browser recorder page. The step-by-step process is in `Demo_Video_Guide.md`. The video itself is included here; rebuild only if the deck or narration changes.