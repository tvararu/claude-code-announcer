#!/usr/bin/env python3

import struct
import sys
import os

def extract_wav_files(package_path, output_dir):
    """Extract WAV files from Unreal package."""

    os.makedirs(output_dir, exist_ok=True)

    with open(package_path, 'rb') as f:
        data = f.read()

    offset = 0
    wav_count = 0
    sound_names = {}

    while offset < len(data) - 4:
        if data[offset:offset+4] == b'RIFF':
            try:
                chunk_size = struct.unpack('<I', data[offset+4:offset+8])[0]

                if offset + 8 + chunk_size > len(data):
                    offset += 1
                    continue

                if data[offset+8:offset+12] != b'WAVE':
                    offset += 1
                    continue

                wav_data = data[offset:offset+8+chunk_size]

                name_start = max(0, offset - 200)
                name_data = data[name_start:offset]

                potential_names = [
                    b'headshot', b'doublekill', b'multikill',
                    b'ultrakill', b'monsterkill'
                ]

                sound_name = None
                for pname in potential_names:
                    if pname in name_data.lower():
                        sound_name = pname.decode('ascii')
                        break

                if sound_name:
                    if sound_name not in sound_names:
                        output_path = os.path.join(output_dir, f'{sound_name}.wav')
                        with open(output_path, 'wb') as out:
                            out.write(wav_data)
                        sound_names[sound_name] = True
                        print(f'Extracted: {sound_name}.wav ({len(wav_data)} bytes)')
                        wav_count += 1
                else:
                    output_path = os.path.join(output_dir, f'sound_{wav_count}.wav')
                    with open(output_path, 'wb') as out:
                        out.write(wav_data)
                    print(f'Extracted: sound_{wav_count}.wav ({len(wav_data)} bytes)')
                    wav_count += 1

                offset += 8 + chunk_size

            except Exception as e:
                offset += 1
        else:
            offset += 1

    print(f'\nTotal WAV files extracted: {wav_count}')
    return wav_count

if __name__ == '__main__':
    package_path = 'umod/Announcer.u'
    output_dir = 'sounds'

    if not os.path.exists(package_path):
        print(f'Error: Package file not found: {package_path}')
        sys.exit(1)

    print(f'Extracting WAV files from {package_path}...')
    extract_wav_files(package_path, output_dir)
