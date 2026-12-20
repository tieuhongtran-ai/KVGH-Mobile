"""Fail-closed preflight for exact plain MOD-01 bundle. Does not alter game security or load paths."""
import argparse
import hashlib
from pathlib import Path
EXPECTED_SHA256 = '2c985642dd1b1c9c929c407b9933418a7bbbdfedde1727267ea21bfe63cd0e25'
EXPECTED_BYTES = 1711538

def verify(path):
    p=Path(path)
    if not p.is_file():
        raise ValueError('MOD01_MISSING: required mod BDD not found')
    if p.stat().st_size != EXPECTED_BYTES:
        raise ValueError('MOD01_WRONG_SIZE: original or unexpected BDD rejected')
    with p.open('rb') as f:
        if hashlib.file_digest(f,'sha256').hexdigest()!=EXPECTED_SHA256:
            raise ValueError('MOD01_WRONG_HASH: original or unexpected BDD rejected')
    return p

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('bundle',type=Path)
    args=parser.parse_args()
    try:
        verify(args.bundle)
    except (ValueError,OSError) as e:
        raise SystemExit(str(e))
    print('MOD01_VERIFIED: exact mod BDD; this verifies a file, not Unity loading')
