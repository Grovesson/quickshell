# Quickshell Bar for Hyprland

A lightweight Quickshell bar designed specifically for OLED screens. It uses a black background and dims its contents after inactivity.

## Installation

`[user@archlinux ~]$ cd .config/quickshell && git clone https://github.com/Grovesson/quickshell.git .`

## Configuration

- Theme.qml in the project root defines the shared colors and fonts.
- bar/Bar.qml controls the layout. Add, remove, or reorder modules in the left, center, and right sections.
- bar/modules/ contains the individual modules. Each module handles its own display and behavior.
