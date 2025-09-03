# fcc-sql-number-guessing
<!-- export file sql -->
pg_dump -cC --inserts -U freecodecamp number_guess > number_guess.sql

<!-- import file sql -->
psql -U postgres < number_guess.sql