# FS/128

FS/128 is a minimalisic filesystem meant to be simple and fast to parse on limited hardware. The filesystem divides the disk into 256x256 byte sectors, where the first 6 contain filesystem metadata, and the following sectors all contain file data.

## Metadata Sectors

- Sector 0 is the boot sector, and may (or may not) contain a bootloader if the disk is expected to be booted to directly.

- Sector 1 contains usage information. Each byte in the sector contains either a `0x00`, meaning the sector is free, or a `0xFF`, meaning the sector is in use. For example, the first 6 bytes of this sector should always be `0xFF`, as these bytes represent the metadata sectors.

- Sector 2, 3, 4 & 5 are combined, and contain back-to-back file entries, meaning there can be at most 64 files on disk.

### File Entries

A single file entry is 16 bytes long, containing a null-terminated string, the filename, and more null-bytes to fill the first 15 bytes of the entry. the final byte contains the index of the first sector of the file. This means that a filename can be at most 14 charcters in length.

Example:

```
t e s t . t x t \0 \0 \0 \0 \0 \0 \0 \x06
```

This file entry represents a file called `text.txt`, which begins in sector 6 of the disk.

If the sector index of a file entry is zero, the file entry is treated as empty, meaning it does not represent a file on disk.

### Filesystem Signature

To verify if a disk contains an FS/128-formatted filesystem, check that the first 6 bytes of sector 1 contain `0xFF`, as these bytes represent the metadata sectors, which should never be marked as 'free'.

## Data Sectors

A file entry points to the first data sector in a file's content, because a file's content is stored as a linked list of sectors. Most of a data sector contains the actual data of a file, except the last byte. This final byte contains the index of the next sector in the file - if there is no next sector, this byte should be null.

## Notes

- Since there is no file-size measure in bytes within file entries, the only way to measure a file's size is to find all of its sectors and disk and count them. This means that files which do not divide perfectly into 256 bytes will have empty space at the end of their final sector. Plaintext files should fill this unused space with null-bytes wheras binary file formats should simply be aware of this limitation and handle it in some way in their spec, such as by storing the actual length of the file somewhere in the header.
