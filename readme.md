# fakerandr

`fakerandr` is a small Bash utility that creates and manages **virtual monitors** using `xrandr`.  
It is useful for testing, streaming, or simulating multi-display setups without physical hardware.

## Features
- Enable a fake monitor on drivers that expose `VIRTUAL` outputs (e.g. Intel with `xf86-video-intel`)
- Mirror the fake monitor to your real display
- Choose any resolution (default: real display’s preferred mode)
- Easily turn off or reset the virtual monitor

## Usage
```bash
./fakerandr.sh [resolution|off|reset|list]
