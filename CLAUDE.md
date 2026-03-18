# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build & Run

Open `BetterRest.xcodeproj` in Xcode and use `Cmd+R` to build and run on the simulator or a device. There is no CLI build tooling — all building is done through Xcode.

## Architecture

This is a single-view SwiftUI iOS app with one meaningful source file: `BetterRest/ContentView.swift`.

**Data flow:** All state lives in `ContentView` as `@State` vars (`wakeUp`, `sleepAmount`, `coffeeAmount`). The computed bedtime is derived reactively — `calculatedBedTime()` is called directly in the view body, so it re-runs on every state change with no explicit trigger needed.

**ML integration:** `SleepCalculator.mlmodel` (Core ML) takes three inputs — wake time in seconds from midnight, desired sleep hours, and coffee cups — and outputs `actualSleep` (seconds). The model is invoked in `calculatedBedTime()` using `CoreML`. The bedtime is `wakeUp - prediction.actualSleep`.

## Branches

- `main` — stable baseline
- `phaseOne` — current working branch (design iteration: removed calculate button, bedtime displays live)
- `phaseTwo` — next phase branch
