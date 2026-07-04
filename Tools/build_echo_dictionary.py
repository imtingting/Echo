#!/usr/bin/env python3
import argparse
import csv
import os
import re
import sqlite3
from dataclasses import dataclass


LEARNING_TAGS = {
    "zk",
    "gk",
    "cet4",
    "cet6",
    "ky",
    "toefl",
    "ielts",
    "gre",
    "bec",
    "tem4",
    "tem8",
}

WORD_PATTERN = re.compile(r"^[A-Za-z][A-Za-z' .-]{0,44}$")
CJK_PATTERN = re.compile(r"[\u4e00-\u9fff]")


@dataclass
class Entry:
    score: int
    word: str
    normalized_word: str
    phonetic: str
    definition: str
    translation: str
    pos: str
    collins: int
    oxford: int
    tag: str
    bnc: int
    frq: int
    exchange: str


def int_value(value: str) -> int:
    try:
        return int(value or 0)
    except ValueError:
        return 0


def normalized_word(word: str) -> str:
    return " ".join(word.strip().lower().split())


def has_learning_tag(tag: str) -> bool:
    tags = {part.strip().lower() for part in tag.split() if part.strip()}
    return not LEARNING_TAGS.isdisjoint(tags)


def rank_score(rank: int, limit: int) -> int:
    if rank <= 0 or rank > limit:
        return 0
    return max(1, (limit - rank) // 300)


def score_row(row: dict[str, str]) -> int:
    collins = int_value(row.get("collins", "0"))
    oxford = int_value(row.get("oxford", "0"))
    bnc = int_value(row.get("bnc", "0"))
    frq = int_value(row.get("frq", "0"))
    tag = row.get("tag", "")

    score = 0
    if oxford:
        score += 120
    if collins:
        score += 60 + collins * 8
    if has_learning_tag(tag):
        score += 70

    score += rank_score(bnc, 50_000)
    score += rank_score(frq, 50_000)

    word = normalized_word(row.get("word", ""))
    if " " in word:
        score += 12
    if "-" in word:
        score += 6

    return score


def should_keep_candidate(row: dict[str, str]) -> bool:
    word = normalized_word(row.get("word", ""))
    translation = row.get("translation", "").strip()

    if not word or not translation:
        return False
    if not WORD_PATTERN.match(word):
        return False
    if not CJK_PATTERN.search(translation):
        return False
    if len(translation) > 1_200:
        return False
    return True


def load_entries(csv_path: str, target_count: int) -> list[Entry]:
    best_by_word: dict[str, Entry] = {}

    with open(csv_path, "r", encoding="utf-8-sig", newline="") as csv_file:
        reader = csv.DictReader(csv_file)
        for row in reader:
            if not should_keep_candidate(row):
                continue

            score = score_row(row)
            if score <= 0:
                continue

            word = row.get("word", "").strip()
            normalized = normalized_word(word)
            entry = Entry(
                score=score,
                word=word,
                normalized_word=normalized,
                phonetic=row.get("phonetic", "").strip(),
                definition=row.get("definition", "").strip(),
                translation=row.get("translation", "").strip(),
                pos=row.get("pos", "").strip(),
                collins=int_value(row.get("collins", "0")),
                oxford=int_value(row.get("oxford", "0")),
                tag=row.get("tag", "").strip(),
                bnc=int_value(row.get("bnc", "0")),
                frq=int_value(row.get("frq", "0")),
                exchange=row.get("exchange", "").strip(),
            )

            previous = best_by_word.get(normalized)
            if previous is None or entry.score > previous.score:
                best_by_word[normalized] = entry

    entries = sorted(
        best_by_word.values(),
        key=lambda item: (-item.score, item.frq or 999_999, item.bnc or 999_999, item.normalized_word),
    )
    return entries[:target_count]


def write_sqlite(entries: list[Entry], output_path: str) -> None:
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    if os.path.exists(output_path):
        os.remove(output_path)

    connection = sqlite3.connect(output_path)
    try:
        connection.execute("PRAGMA journal_mode = OFF")
        connection.execute("PRAGMA synchronous = OFF")
        connection.execute(
            """
            CREATE TABLE dictionary_entries (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                word TEXT NOT NULL,
                normalized_word TEXT NOT NULL UNIQUE,
                phonetic TEXT,
                definition TEXT,
                translation TEXT NOT NULL,
                pos TEXT,
                collins INTEGER NOT NULL DEFAULT 0,
                oxford INTEGER NOT NULL DEFAULT 0,
                tag TEXT,
                bnc INTEGER NOT NULL DEFAULT 0,
                frq INTEGER NOT NULL DEFAULT 0,
                exchange TEXT
            )
            """
        )
        connection.executemany(
            """
            INSERT INTO dictionary_entries (
                word,
                normalized_word,
                phonetic,
                definition,
                translation,
                pos,
                collins,
                oxford,
                tag,
                bnc,
                frq,
                exchange
            )
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            [
                (
                    entry.word,
                    entry.normalized_word,
                    entry.phonetic,
                    entry.definition,
                    entry.translation,
                    entry.pos,
                    entry.collins,
                    entry.oxford,
                    entry.tag,
                    entry.bnc,
                    entry.frq,
                    entry.exchange,
                )
                for entry in entries
            ],
        )
        connection.execute(
            "CREATE INDEX idx_dictionary_entries_normalized_word ON dictionary_entries(normalized_word)"
        )
        connection.execute("CREATE INDEX idx_dictionary_entries_word ON dictionary_entries(word)")
        connection.execute(
            """
            CREATE TABLE dictionary_metadata (
                key TEXT PRIMARY KEY,
                value TEXT NOT NULL
            )
            """
        )
        connection.executemany(
            "INSERT INTO dictionary_metadata (key, value) VALUES (?, ?)",
            [
                ("source", "ECDICT"),
                ("variant", "echo_mvp_compact"),
                ("entry_count", str(len(entries))),
            ],
        )
        connection.commit()
        connection.execute("VACUUM")
    finally:
        connection.close()


def main() -> None:
    parser = argparse.ArgumentParser(description="Build Echo compact dictionary from ECDICT CSV.")
    parser.add_argument("csv_path")
    parser.add_argument("output_path")
    parser.add_argument("--target-count", type=int, default=30_000)
    args = parser.parse_args()

    entries = load_entries(args.csv_path, args.target_count)
    write_sqlite(entries, args.output_path)

    print(f"Created {args.output_path}")
    print(f"Entries: {len(entries)}")


if __name__ == "__main__":
    main()
