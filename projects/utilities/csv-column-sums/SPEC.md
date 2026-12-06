# Numeric CSV column sums

Read a positive record count n on the first line, followed by n CSV records, each exactly three signed base-10 integers separated by commas. No header, quoting, escaped fields or surrounding whitespace. Output the three exact column sums in order. Six fixtures include signed, zero, single-row, distinct columns, and 1000/10000 rows timed. This is a deliberately restricted numeric CSV aggregation task, not a general RFC CSV parser. No third-party dependencies.
