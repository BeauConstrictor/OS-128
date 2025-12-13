# FS/128

FS/128 is a minimalisic filesystem meant to be simple and fast to parse on limited hardware. The filesystem divides the disk into 256x256 byte sectors, where the first 6 contain filesystem metadata, and the following sectors all contain file data.

## Metadata Sectors

- Sector 0 is the boot sector, and may (or may not) contain a bootloader if the disk is expected to be booted to directly.

- Sector 1 contains usage information. Each byte in the sector contains either a `0x00`, meaning the sector is free, or a `0xFF`, meaning the sector is in use. For example, the first 6 bytes of this sector should always be `0xFF`, as these bytes represent the metadata sectors.

- Sector 2, 3, 4 & 5 are combined, and contain back-to-back file entries, followed by a `0x11` byte.

### File Entries

A single file entry is made up of a null-terminated string representing the filename, and a byte pointing to the first sector that contains file data.

If a parser expects to read a file entry and instead reads a `0x11` byte, the parser should stop reading file entries, as this byte marks the end of the file table.

### Filesystem Signature

To verify if a disk contains an FS/128-formatted filesystem, check that the first 6 bytes of sector 1 contain `0xFF`, as these bytes represent the metadata sectors, which should never be marked as 'free'.

## Data Sectors

A file entry points to the first data sector in a file's content, because a file's content is stored as a linked list of sectors. Most of a data sector contains the actual data of a file, except the last byte. This final byte contains the index of the next sector in the file - if there is no next sector, this byte should be null.
