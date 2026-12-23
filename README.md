# AgentOffice

**English** | [한국어](README.ko.md)

[![App Store](https://img.shields.io/badge/App_Store-AgentOffice-0D96F6?logo=apple)](https://apps.apple.com/app/id6831552997)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

**See your Claude Code and Codex sessions at work, as a pixel-art office on your Mac and iPhone.**

Every coding session becomes an employee. Every tool call sends them to a room.
When a session needs your approval, its employee raises a hand, so you can tell at a glance
who is working, who is waiting for you and who is done.

| 2D floor plan | 3D building | 3D floor |
|---|---|---|
| ![The 2D floor plan](docs/images/floor-plan.png) | ![The building in cutaway](docs/images/building.png) | ![One floor in 3D](docs/images/floor-3d.png) |

> AgentOffice is an independent project. It is not made by, affiliated with or endorsed by Anthropic or OpenAI.

## Features

- **One floor per project.** Sessions are grouped by the folder they run in. The floor list shows who is at work on each.
- **Rooms follow the work.** Employees walk to the room for the tool they are using, around the furniture.

  | Room | Tools |
  |---|---|
  | Archive | Read, Grep, Glob |
  | Dev room | Edit, Write |
  | Server room | Bash |
  | Research room | WebSearch, WebFetch |
  | Meeting room | Planning, to-do lists, starting subagents |
  | Break room | Resting after a reply |
  | Workspace | Everything else |

- **Answer permission questions from the app.** When a session asks to use a tool, the question shows above the office and as a notification, with the command it will run. Allow or Deny there, on your iPhone, or in the terminal as usual: whichever answers first wins.
- **See it before you set it up.** The Mac setup guide and the iPhone welcome guide show a live office with made-up work. Nothing in the preview leaves the device.
- **Status at a glance.** A tag over each head shows *working*, *waiting for you* or *resting*. Employees waiting for approval raise a hand.
- **A resident team.** Custom subagents sit at their own desks in department uniforms. When they get work, the same character walks to the briefing, then to the work, and back.
- **2D or 3D.** Switch between a top-down floor plan and a building in cutaway. Tap a floor to open it in 3D, then drag to turn and pinch to zoom.
- **iPhone companion.** The Mac sends a small summary to your private iCloud database, and the iPhone app shows the same office. It tells you when the Mac is offline.
- **Follows your folders.** Renaming a project folder renames its floor. Deleting it closes the floor.
- **English and Korean.**

## How it works

```
Claude Code / Codex ──hook──▶ JSON Lines files ──▶ Mac app ──CloudKit (summary only)──▶ iPhone app
```

1. The AgentOffice [plugin](https://docs.claude.com/en/docs/claude-code/plugins) adds a [hook](https://docs.claude.com/en/docs/claude-code/hooks) to Claude Code, and the same plugin adds one to Codex. On each event it runs [`agentoffice-event.sh`](plugin/scripts/agentoffice-event.sh), which appends one line to a file for that session.
2. The Mac app reads that folder, works out where each session is and what it is doing, and draws the office.
3. The Mac app uploads a summary of each employee to your **private** CloudKit database.
4. The iPhone app reads that summary and draws the same office. It is view only.

## Privacy

AgentOffice is built to show *what kind of work* is happening, never the work itself.

- The hook records only an allow-list of fields: event name, the app (Claude Code or Codex), session ID, tool name, subagent type, the project **folder name** and the time.
- Prompts, tool inputs, command text, file contents and full paths are **never** recorded.
- Permission questions are the one exception: while a question is open, it shows the command or file it is about, so you can decide safely. It is readable only by you and deleted as soon as it is answered. To reach the iPhone, the command is stored end-to-end encrypted in your private iCloud database, so not even Apple can read it; the notification itself names only the employee and the tool.
- Event files stay on your Mac, readable only by you (`600`).
- iCloud receives only each employee's name, floor, room, status, role and last activity time, and open permission questions with the command end-to-end encrypted, in your private database.
- The Mac app runs in the App Sandbox and uses only the folder you choose.
- The iPhone app sends back only your Allow or Deny answers.
- Full details: [Privacy Policy](https://yujeongleeeee.github.io/AgentOffice/privacy).

## Requirements

- macOS 26 for the Mac app, iOS 26 for the iPhone app
- [Claude Code](https://docs.claude.com/en/docs/claude-code/overview), [Codex](https://developers.openai.com/codex), or both
- An iCloud account, signed in on both devices, to use the iPhone app

## Getting started

1. **Install the plugin.** In Claude Code, run:
   ```
   /plugin install agentoffice --marketplace YUJEONGLEEEEE/AgentOffice
   ```
   On Claude Code versions before 2.1.275, add the marketplace first:
   ```
   /plugin marketplace add YUJEONGLEEEEE/AgentOffice
   /plugin install agentoffice@agentoffice
   ```
   Then run `/reload-plugins`, or start a new session. The events folder is created with the first event.

   For Codex, run this in a terminal:
   ```
   codex plugin marketplace add YUJEONGLEEEEE/AgentOffice && codex plugin add agentoffice@agentoffice
   ```
   Then start Codex. When it asks you to review new hooks, choose to trust them; Codex runs hooks only after you trust them. You can also trust them later with `/hooks`.
2. **Get the app.** [AgentOffice on the App Store](https://apps.apple.com/app/id6831552997). One free download gets you both the iPhone and the Mac app.
3. **Choose the AgentOffice folder.** On first launch a setup guide walks you through it. Pick `~/Library/Application Support/AgentOffice`. You can open the guide again from **Help > AgentOffice Setup Guide**.

To update the plugin, run `/plugin` and open **Installed**. To remove it, run `claude plugin uninstall agentoffice@agentoffice`. The event files stay in the events folder until you delete them.

## Built with

Swift 6, AppKit, UIKit, SpriteKit, RealityKit, SwiftUI, CloudKit and Swift Testing. Routes around furniture use A\* search on a walking grid.

The app source code is private. This repository holds the plugin for Claude Code and Codex, the privacy policy and this guide.

## Roadmap

- [x] Signed and notarized Mac download on GitHub Releases
- [x] A Claude Code plugin that installs the hook
- [x] A setup guide in the Mac app
- [x] A live office preview in the setup guides, without Claude Code
- [x] Answer permission questions from the Mac and the iPhone, with notifications
- [x] iPhone app on the App Store
- [x] Mac app on the App Store, in the same listing
- [x] Codex support
- [ ] Support for more coding agents

## License

The plugin in this repository is under the [MIT](LICENSE) license.
