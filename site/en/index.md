---
layout: home

hero:
  name: harth
  text: Native TUI in Lua
  tagline: A terminal framework in pure Lua 5.4, zero dependencies, made to be read and hacked.
  image:
    src: /logo.svg
    alt: harth
  actions:
    - theme: brand
      text: Get started
      link: /en/guide/
    - theme: alt
      text: "Tutorial: a mini game"
      link: /en/tutorial/

features:
  - title: Pure Lua, zero dependencies
    details: Elm loop, cell buffer, layout and components - all in Lua 5.4 you can read.
  - title: Diff renderer
    details: Only the bytes that changed reach the terminal. No flicker, no wasted redraws.
  - title: Genuinely testable
    details: A built-in headless harness - send keys, control the clock and assert the screen as text.
  - title: Pluggable driver
    details: Pure-Lua stty by default; a native POSIX C driver is optional (harth-native).
---
