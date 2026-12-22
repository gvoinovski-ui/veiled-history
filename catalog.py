import json
from pathlib import Path
root = Path(__file__).parent
cases = json.loads((root/'assets/chapters.json').read_text())
with (root/'Campaign.md').open('w') as out:
    print('# Veiled History\n', file=out)
    print(f'{len(cases)} chapter pitches. Dates anchor a subject, event or disclosure. Some dates are approximate and many theories arose much later. Classifications are provisional. Documented cases include real secret operations. Disputed cases involve unresolved questions. Legends lack reliable support. Debunked claims conflict with the evidence.\n',file=out)
    previous = None
    for number,c in enumerate(cases,1):
        y = c['year']
        era = next(label for end,label in [(500,'Antiquity'),(1500,'500–1499'),(1800,'1500–1799'),(1900,'1800–1899'),(1946,'1900–1945'),(2000,'1946–1999'),(9999,'2000 onward')] if y<end)
        if era != previous:
            print(f'## {era}\n',file=out)
            previous=era
        date=f'c. {-y} BCE' if y<0 else f'{y} CE'
        print(f"**{number:03} · {c['title']}**  \n{date} · {c['place']} · {c['category']}  \n{c['question']}\n",file=out)
