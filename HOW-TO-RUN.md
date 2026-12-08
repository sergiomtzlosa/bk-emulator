The emulator is looking for the BK ROM file in `/usr/share/bk/B11M_BOS.ROM` but can't find it. The ROM files are in the `Rom` directory of your project. You need to either:

1. **Set BK_PATH environment variable** (recommended):
```bash
BK_PATH=Rom /path/bk-emulator/bk -3 -B root.bkd
```

2. **Or run from the project directory**:
```bash
cd /path/bk-emulator
BK_PATH=Rom ./bk -3 -B root.bkd
```

3. **Or install ROM files system-wide** (optional):
```bash
sudo mkdir -p /usr/share/bk
sudo cp /path/bk-emulator/Rom/* /usr/share/bk/
```
