-- import file csv, buat nama tabelnya 'layoffs'
-- buat tabel salinan dari tabel yang diimport

CREATE TABLE layoffs1
LIKE layoffs;
INSERT INTO layoffs1
SELECT * FROM layoffs;

-- kita buat tipe kolom date dari text ke date(YYYY-MM-DD)
UPDATE layoffs1
SET 
date=(
STR_TO_DATE(date,'%m/%d/%Y'));

ALTER TABLE layoffs1
MODIFY COLUMN `date` date;

-- kita cek berapa nilai duplikat
SELECT COUNT(*) FROM layoffs;
SELECT COUNT(*) FROM (SELECT DISTINCT * FROM layoffs) as x;

-- kita akan menggunakan row_number untuk mengecek data duplikat
SELECT * FROM(
SELECT *, ROW_NUMBER()OVER(PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, date, stage, country, funds_raised_millions) as row_num FROM layoffs) as y
WHERE row_num>1;

-- buat tabel dari layoffs1 dengan tambahan kolom untuk row_numbernya
CREATE TABLE layoffs2
LIKE layoffs1;

ALTER TABLE layoffs2
ADD COLUMN row_num INT;

INSERT INTO layoffs2
SELECT *, ROW_NUMBER()OVER(PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, date, stage, country, funds_raised_millions) as row_num FROM layoffs1;

-- hapus data dengan row_number >1 karena mereka duplikat
DELETE FROM layoffs2
WHERE row_num>1;

SELECT COUNT(*) FROM layoffs1;
SELECT COUNT(*) FROM layoffs2;

-- memperbaiki struktur, format data, dan pembersihan teks
-- company
SELECT company, TRIM(company)
FROM layoffs2;
UPDATE layoffs2
SET company=TRIM(company);

-- industry
SELECT DISTINCT industry FROM layoffs2
ORDER BY 1;

SELECT industry, TRIM(industry)
FROM layoffs2;
UPDATE layoffs2
SET industry=TRIM(industry);

SELECT DISTINCT industry FROM layoffs2
WHERE industry LIKE'Crypto%';

UPDATE layoffs2
SET industry='Crypto'
WHERE industry LIKE 'Crypto%';

-- country
SELECT DISTINCT country
FROM layoffs2
ORDER BY 1;

UPDATE layoffs2
SET country=TRIM(TRAILING'.' FROM country)
WHERE country LIKE 'United States%';

-- mengisi nilai null di kolom industry
SELECT * FROM layoffs2
WHERE industry IS NULL
OR industry='';

SELECT * FROM layoffs2
WHERE company = 'Airbnb';

-- buat self join untuk mengisi industri yang sama
SELECT t1.industry, t2.industry FROM layoffs2 as t1
JOIN layoffs2 as t2
ON t1.company=t2.company
AND t1.location=t2.location
WHERE (t1.industry IS NULL OR t1.industry = '')
AND t2.industry IS NOT NULL;

UPDATE layoffs2
SET industry = NULL
WHERE industry = '';

UPDATE layoffs2 as t1
JOIN layoffs2 as t2
ON t1.company=t2.company
SET t1.industry=t2.industry
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL;

-- hapus nilai tidak dipakai
SELECT * FROM layoffs2
WHERE total_laid_off IS NULL AND percentage_laid_off IS NULL;
DELETE FROM layoffs2
WHERE total_laid_off IS NULL AND percentage_laid_off IS NULL;

ALTER TABLE layoffs2
DROP COLUMN row_num;