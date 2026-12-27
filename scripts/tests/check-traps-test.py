#!/usr/bin/env python3
"""scripts/check-traps.sh finds the traps it names, with this machine's find and awk.

It once found nothing at all on Linux: GNU find refused the awk program, which held a second {}, and the script took a
find that failed for one that found nothing. So each trap is put in a file here, and has to be reported."""
import pathlib
import subprocess
import sys
import tempfile

SCRIPT = pathlib.Path(__file__).resolve().parent.parent / 'check-traps.sh'
TRAPS = {
    'a second pointer after __weak': '    __weak UIView *a = x, *b = x;',
    'an NSError in the log': '    SGLog(@"failed: %@", error);',
    'an observer on the main queue': '    [NSNotificationCenter.defaultCenter addObserverForName:AVAudioSessionRouteChangeNotification object:nil '
                                     'queue:NSOperationQueue.mainQueue usingBlock:^(NSNotification *n) { [self x]; }];',
    'a timer without a tolerance': '    timer = [NSTimer scheduledTimerWithTimeInterval:1 repeats:YES block:^(NSTimer *t) { [self x]; }];',
}


def check(line):
    with tempfile.TemporaryDirectory() as root:
        source = pathlib.Path(root) / 'Shared'
        source.mkdir()
        (source / 'Trap.m').write_text(f'void f(UIView *x, NSError *error) {{\n{line}\n}}\n')
        return subprocess.run(['sh', str(SCRIPT), root], capture_output=True, text=True)


failed = 0
for name, line in TRAPS.items():
    done = check(line)
    if done.returncode == 0 or 'Shared/Trap.m:2:' not in done.stderr:
        print(f'not reported: {name}\n{done.stdout}{done.stderr}', file=sys.stderr)
        failed = 1
clean = check('    [x setNeedsLayout];')
if clean.returncode:
    print(f'reported without a trap:\n{clean.stderr}', file=sys.stderr)
    failed = 1
sys.exit(failed)
