import traceback
import argparse
import sys
import os

class DiskFullError(Exception): ...
class BootSectorTooBigError(Exception): ...

def sector(num: int) -> int:
    return 256 * num

def fail(text: str) -> None:
    print("\x1b[31m" + "fs128-tool: " + text + "\x1b[0m", file=sys.stderr)
    sys.exit(1)

class Filesystem:
    """Create a FS/128 filesystem image."""
    
    def __init__(self):
        self.image = bytearray(65536)
        
        for i in range(6):
            self.mark_used(i)
            
        self.image[sector(2)] = 0x11
        self.file_table_end = sector(2)
        
    def is_used(self, sector_idx: int) -> int:
        return self.image[sector(1) + sector_idx] == 0xff
    def mark_used(self, sector_idx: int) -> int:
        self.image[sector(1) + sector_idx] = 0xff
    def mark_free(self, sector_idx: int) -> int:
        self.image[sector(1) + sector_idx] = 0x00
    def get_free(self) -> int:
        for i in range(6, 256):
            if not self.is_used(i): return i
        raise DiskFullError("not enough space left to allocate more sectors")
        
    def add_file(self, filename: str, content: bytearray) -> None:
        sector_idx = self.get_free()
        
        if self.file_table_end > sector(5) - len(filename) - 3:
            raise DiskFullError("not enough space left to add more files")
        
        for ch in filename:
            self.image[self.file_table_end] = ord(ch) & 0xff
            self.file_table_end += 1
        self.image[self.file_table_end] = 0x00
        self.file_table_end += 1
        self.image[self.file_table_end] = sector_idx
        self.file_table_end += 1
        self.image[self.file_table_end] = 0x11
        
        byte_in_sector = 0
        self.mark_used(sector_idx)
        for byte in content:
            if byte_in_sector == 255:
                byte_in_sector = 0
                new_sector = self.get_free()
                self.image[sector(sector_idx) + 255] = new_sector
                self.mark_used(new_sector)
                sector_idx = new_sector
            self.image[sector(sector_idx) + byte_in_sector] = byte
            byte_in_sector += 1
        self.image[sector(sector_idx) + 255] = 0x00

def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        prog="fs128-tool",
        description="generate fs/128 filesystem images",
    )
    
    parser.add_argument(
        "-b", "--boot",
        required=True,
        help="boot sector binary"
    )
    
    parser.add_argument(
        "-o", "--out",
        default="./a.out",
        help="path of the final image"
    )
    
    parser.add_argument(
        "-s", "--stdout",
        action="store_true",
        help="output the final image to stdout, instead of a file"
    )
    
    parser.add_argument(
        "-t", "--traceback",
        action="store_true",
        help="print full traceback information"
    )

    parser.add_argument(
        "files",
        nargs="*",
        help="files to add to the image"
    )
    
    return parser.parse_args()          

def main(args: argparse.Namespace) -> None:
    fs = Filesystem()
    
    if not os.path.exists(args.boot):
        raise FileNotFoundError(f"{args.boot}: no such file or directory")
    with open(args.boot, "rb") as f:
        data = f.read()
        if len(data) > 256:
            raise BootSectorTooBigError("boot sector binary is larger than 256 "
                                        "bytes")
        fs.image[:256] = data
        
    for f in args.files:
        if not os.path.exists(f):
            fail(f"{f}: no such file or directory")
        name = os.path.basename(f)
        with open(f, "rb") as f:
            data = f.read()
        fs.add_file(name, data)
    
    if args.stdout:
        sys.stdout.buffer.write(fs.image)
        sys.stdout.buffer.flush()
    else:
        with open(args.out, "wb") as f:
            f.write(fs.image)
            
if __name__ == "__main__":
    args = parse_args()
    try:
        main(args)
    except Exception as e:
        if args.traceback:
            traceback.print_exc()
        else:
            fail(str(e))
