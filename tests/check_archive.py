"""Check the archived wide-format reference run, not the Windows live CSV."""
import csv
from pathlib import Path

path = Path(__file__).resolve().parents[1] / 'docs/data/ChatGPTrees_24h_Samples_GoogleSheets.csv'
with path.open(encoding='utf-8-sig', newline='') as source:
    rows = list(csv.DictReader(source))
times = [int(r['elapsed_ms']) for r in rows]
day = 86400000
assert [int(r['sample_index']) for r in rows] == list(range(4620))
gaps = [b-a for a,b in zip([0]+times, times+[day])]
assert min(gaps) > 0 and max(gaps) <= 60000
assert sum(t < 1800000 for t in times) == 1800
print(f'{len(rows)} sets; longest gap {max(gaps)/1000:.3f} s')
for i, expected in enumerate([136.91, -211.10, -275.31], 1):
    key = f'TREE_{i:02}'
    values = [float(r[key+'_signed_est_mV']) for r in rows]
    assert all(abs(v) == float(r[key+'_ADC_mV']) for v,r in zip(values,rows))
    mean = sum(v*dt for v,dt in zip([values[0]]+values,gaps))/day
    assert round(mean,2) == expected
    print(f'{key}: {mean:+.2f} mV (time-weighted)')
