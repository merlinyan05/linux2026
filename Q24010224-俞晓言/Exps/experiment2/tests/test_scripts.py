"""Run isolated behavior checks with Ubuntu's Bash, without third-party packages."""
from pathlib import Path
import json
import math
import os
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
CHECKS = []

def run(name, *args, stdin=None, cwd=None):
    return subprocess.run(['bash', str(ROOT/'src'/name), *map(str,args)],
                          input=stdin, text=True, capture_output=True, cwd=cwd)

def check(label, condition):
    CHECKS.append({'case':label, 'passed':bool(condition)})
    if not condition:
        raise AssertionError(label)

for source in sorted((ROOT/'src').glob('*.sh')):
    check('syntax '+source.name, subprocess.run(['bash','-n',str(source)]).returncode == 0)
v = run('01-variables.sh')
check('child inherits only exported var2', 'Child bash:\nvar1=<>\nvar2=<I am global varible>' in v.stdout)
check('parent keeps both variables', 'Parent bash:\nvar1=<welcome to use local variable>\nvar2=<I am global varible>' in v.stdout)
with tempfile.TemporaryDirectory(prefix='exp2-quotes-') as folder:
    for name in ['alpha.txt','two words.txt']:
        Path(folder,name).touch()
    q = run('02-quotes.sh',cwd=folder).stdout
    for expected in ['echo * => alpha.txt two words.txt','echo "*" => *',
                     'echo $var3 => alpha.txt two words.txt','echo "$var3" => *',"echo '$var3' => $var3"]:
        check('quoting '+expected,expected in q)
for hour in range(24):
    expected = 'morning' if 1 <= hour <= 11 else 'afternoon' if 12 <= hour <= 17 else 'evening'
    result = run('03-greeting.sh',f'{hour:02d}')
    check('greeting '+str(hour),result.returncode == 0 and f'Good {expected} !!' in result.stdout)
for hour in ['24','-1','abc','8','']:
    check('reject hour '+repr(hour),run('03-greeting.sh',hour).returncode == 2)
check('reject extra hours',run('03-greeting.sh','01','02').returncode == 2)
for a,b,relation in [(8,2,'greater'),(2,8,'less'),(5,5,'equal'),(-3,0,'less'),(999999999,-999999999,'greater')]:
    result=run('04-compare.sh',stdin=f'{a}\n{b}\n')
    check(f'compare {a}/{b}',result.returncode == 0 and f'{a} is {relation} than {b}' in result.stdout if relation != 'equal' else result.returncode == 0 and f'{a} is equal to {b}' in result.stdout)
for invalid in ['abc','08','1.5','1000000000','+2','']:
    check('reject compare '+repr(invalid),run('04-compare.sh',stdin=f'{invalid}\n2\n').returncode == 2)
check('compare EOF',run('04-compare.sh',stdin='').returncode == 2)
for args,expected in [((),'-3'),(('20000','30000'),'20000'),(('-7','-8','-1'),'-8'),(('5',),'5')]:
    result=run('05-minimum.sh',*args)
    check('minimum '+repr(args),result.returncode == 0 and result.stdout.strip() == expected)
check('minimum rejects text',run('05-minimum.sh','abc').returncode == 2)
with tempfile.TemporaryDirectory(prefix='exp2-exec-') as folder:
    check('empty executable directory',run('06-count-executable.sh',cwd=folder).stdout.strip()=='Total of 0 files executable')
    for name,mode in [('run.sh',0o755),('two words.sh',0o755),('.hidden-run',0o755),('plain.txt',0o644)]:
        Path(folder,name).touch()
        os.chmod(Path(folder,name),mode)
    Path(folder,'directory').mkdir()
    os.symlink('run.sh',Path(folder,'linked-run'))
    os.symlink('missing',Path(folder,'broken-link'))
    check('files hidden spaces symlink directory',run('06-count-executable.sh',cwd=folder).stdout.strip()=='Total of 4 files executable')
for n in [-3,0,1,2,3,4,9,25,29,49,97,99991]:
    prime=n>=2 and all(n%d for d in range(2,math.isqrt(n)+1))
    expected=f'{n} is a prime!' if prime else f'{n} is not a prime!'
    result=run('07-prime.sh',n)
    check('prime '+str(n),result.returncode == 0 and result.stdout.strip()==expected)
for args in [(),('abc',),('08',),('2','3'),('1000000000',)]:
    check('reject prime '+repr(args),run('07-prime.sh',*args).returncode==2)
print(json.dumps({'total':len(CHECKS),'passed':sum(c['passed'] for c in CHECKS),'checks':CHECKS},ensure_ascii=False,indent=2))
