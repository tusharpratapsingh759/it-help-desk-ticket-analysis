# Demo Video Guide

## Recorded deliverable

The submission folder contains `demo/IT_Helpdesk_Project_Walkthrough.mp4`, a 5 minute 27 second narrated walkthrough made before the latest KPI reconciliation. Its slide 5 narration incorrectly says no Python–Oracle comparison was completed. The narration source `demo/narration.json` and `Demo_Script.md` have been updated with the verified subset result. Rebuild and review the MP4 before submitting it. It is a slide presentation, not a live recording of Power BI interactions or Oracle SQL execution.

The narration uses the project's verified Python/Power BI results. Current narration should say Oracle and Python match on the 52,500-row staging subset, while 14,191 rows remain unimported and the full three-tool reconciliation is incomplete. SLA numbers are described as classroom assumptions because the source dataset has no official SLA policy.

## Play the video

1. Open `FINAL_SUBMISSION/demo/IT_Helpdesk_Project_Walkthrough.mp4` in Microsoft Edge or another MP4 player.
2. Confirm the video and narration play. Edge showed a total duration of 5:27 during playback on the build computer.
3. Submit this MP4 together with the presentation and project report if the instructor accepts a narrated slide walkthrough.

## Rebuild it after editing the slides or narration

No extra Python libraries were needed. This build uses Microsoft PowerPoint to export slide images, the built-in Windows speech voice, and Microsoft Edge's local video recorder page.

1. Keep `IT_Helpdesk_Project_Presentation.pptx`, `demo/narration.json`, and `demo/prepare_demo_video.ps1` in their current submission locations.
2. Open PowerShell in `FINAL_SUBMISSION/demo`.
3. Run: `powershell -NoProfile -ExecutionPolicy Bypass -File .\prepare_demo_video.ps1`
4. The script prints a temporary folder path and creates slide PNGs, narration WAV files, a preview page, and `record.html` in that folder.
5. Open the generated `record.html` in Microsoft Edge. Click **Record and play walkthrough** once, then let all ten slides and narration finish. Edge downloads `IT_Helpdesk_Project_Walkthrough.mp4` when the recording is complete.
6. Copy the downloaded MP4 into `FINAL_SUBMISSION/demo/` and play it once to verify it.

The PowerPoint and browser tools must already be installed and available. The script does not install software. The browser should report an MP4 recorder; if it reports only WebM, it will create a `.webm` file instead.

## If a live dashboard demonstration is required

Record a separate screen capture in Power BI Desktop. Show the three report pages, change and clear the date/priority/category/status slicers, and use the date drill-down. Do not present the narrated slide video as a live Power BI demonstration. If Oracle is shown, state that 52,500 of 66,691 rows reached staging; Python and Oracle agree on that subset, while the reporting fact table is empty and full three-tool reconciliation is incomplete.