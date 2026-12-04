
CREATE   PROCEDURE [dbo].[AOC2026_Day3]
(
	@Type varchar(10) = 'Real'
)
AS
BEGIN

	-------------------
	-- Data handling --
	-------------------
	DROP TABLE IF EXISTS #splits;
	DROP TABLE IF EXISTS #numSplits;

	DECLARE @StringData TABLE (DayData nvarchar(max));
	-- Workaround because the INSERT cannot happen during another INSERT
	EXEC usp_RetrieveData @Year=2026, @Day=3, @Type=@Type;
	
	INSERT INTO @StringData
	EXEC usp_RetrieveData @Year=2026, @Day=3, @Type=@Type;
	
	SELECT SUBSTRING(split.value, numbers.value, 1) AS val, numbers.value as x, split.ordinal AS y
	INTO #splits
	FROM @StringData as StringData
	CROSS APPLY STRING_SPLIT(StringData.DayData, CHAR(10), 1) as split
	CROSS JOIN GENERATE_SERIES(1, 200, 1) AS numbers
	WHERE numbers.value <= LEN(split.value)
		AND SUBSTRING(split.value, numbers.value, 1) = '#';

	---------------------
	-- Phase 1 solving --
	---------------------
	SELECT * 
	FROM #splits AS CoinHautGauche
	INNER JOIN #splits AS CoinHautDroit ON CoinHautDroit.y = CoinHautGauche.y AND CoinHautDroit.x > CoinHautGauche.x
	INNER JOIN #splits AS CoinBasGauche ON CoinBasGauche.x = CoinHautGauche.x AND CoinBasGauche.y = CoinHautGauche.y + CoinHautDroit.x - CoinHautGauche.x
	INNER JOIN #splits AS CoinBasDroit ON CoinBasDroit.x = CoinHautDroit.x AND CoinBasDroit.y = CoinBasGauche.y

	-----------------------
	---- Phase 2 solving --
	-----------------------
	SELECT CoinHautGauche.x as HG_x
		, CoinHautGauche.y AS HG_y
		, '|' as '|'
		, CoinHautDroit.x as HD_x
		, CoinHautDroit.y AS HD_y
		, '|' as '|'
		, CoinBasDroit.x as BD_x
		, CoinBasDroit.y AS BD_y
		, '|' as '|'
		, CoinBasGauche.x as BG_x
		, CoinBasGauche.y AS BG_y
	FROM #splits AS CoinHautGauche
	INNER JOIN #splits AS CoinHautDroit ON CoinHautDroit.x <> CoinHautGauche.x OR CoinHautDroit.y <> CoinHautGauche.y
	INNER JOIN #splits AS CoinBasDroit ON CoinBasDroit.y = CoinHautDroit.y + CoinHautDroit.x - CoinHautGauche.x AND CoinBasDroit.x = CoinHautDroit.x - CoinHautDroit.y + CoinHautGauche.y
	INNER JOIN #splits AS CoinBasGauche ON CoinBasGauche.y = CoinBasDroit.y + CoinBasDroit.x - CoinHautDroit.x AND CoinBasGauche.x = CoinBasDroit.x - CoinBasDroit.y + CoinHautDroit.y
	WHERE CoinHautDroit.x BETWEEN CoinHautGauche.x AND CoinBasDroit.x
		AND CoinBasDroit.y BETWEEN CoinHautDroit.y AND CoinBasGauche.y
		AND CoinHautGauche.x+CoinHautGauche.y < CoinBasDroit.x+CoinBasDroit.y
	ORDER BY 1,2,3,4,5,6,7,8,9,10,11
END