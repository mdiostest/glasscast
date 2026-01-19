# Glasscast – AI Workflow Guide

This document describes how AI assistance is used in this repo and the
expectations for collaboration.

## AI-first workflow
- Start with a clear, bounded task and expected outcome.
- Prefer small, reviewable changes over large refactors.
- Keep MVVM separation strict: ViewModels own state, Views render only.
- Avoid over-engineering; ship the simplest viable implementation.

## How Cursor is used
- Use code search to build context before editing.
- Make changes with minimal diffs and keep files focused.
- Run lint checks after substantive edits and fix issues immediately.
- Prefer adding new files over editing unrelated files.

## Prompting strategy
- Provide explicit requirements and constraints (what to do and what not to do).
- Specify scope (files, modules, and architecture boundaries).
- Call out UX expectations (simple vs. styled, no navigation vs. tabs).
- Ask for verification steps when needed.

## Iteration and debugging
- Implement in small increments and validate each step.
- When errors appear, isolate the smallest failing surface and fix it.
- Avoid speculative changes; only adjust code related to the issue.
- Keep user-facing error messages clear and actionable.

## Project context
- App: Glasscast – minimal weather app.
- Architecture: MVVM, clean separation of concerns.
- UI: iOS 26 Liquid Glass (glassEffect, translucent surfaces, smooth animations).
- Backend: Supabase (auth + favorite cities with RLS).
- Networking: Async/await, proper error handling.
- State: ObservableObject, @State, @StateObject.
- Security: Supabase keys via environment/config, never hardcoded.

## Engineering guidelines
- Prefer simple, readable SwiftUI code.
- No over-engineering.
- Explain decisions briefly when helpful.
- Flag mistakes or better approaches instead of blindly coding.