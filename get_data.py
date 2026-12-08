import csv, os, pathlib, requests
from dotenv import load_dotenv

load_dotenv()

aoc_day = int(input('day: '))

out = pathlib.Path(f"data/day{aoc_day}.csv")
out.parent.mkdir(exist_ok=True)

def get_data(day:int):

    r = requests.get(
        f"https://adventofcode.com/2026/day/{day}/input",
        cookies={"session": os.environ["AOC_SESSION"]},
        timeout=10,
    )
    r.raise_for_status()

    with out.open("w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["line_no", "raw"])
        for i, line in enumerate(r.text.splitlines(), 1):
            w.writerow([i, line])

if __name__ == '__main__':
    get_data(aoc_day)