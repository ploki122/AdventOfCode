
CREATE   PROCEDURE [dbo].[AOC2026_Day2]
(
	@Type varchar(10) = 'Real'
)
AS
BEGIN
	-- DECALRE @Type varchar(10) = 'Real'
	-------------------
	-- Data handling --
	-------------------
	DROP TABLE IF EXISTS #splits;
	DROP TABLE IF EXISTS #numSplits;

	DECLARE @StringData TABLE (DayData nvarchar(max));
	-- Workaround because the INSERT cannot happen during another INSERT
	EXEC usp_RetrieveData @Year=2026, @Day=2, @Type=@Type;
	
	INSERT INTO @StringData
	EXEC usp_RetrieveData @Year=2026, @Day=2, @Type=@Type;
	
	SELECT SUBSTRING(StringData.DayData, racine.value, 1) as target, racine.value AS ordre
	INTO #splits
	FROM @StringData as StringData
	CROSS JOIN GENERATE_SERIES(1, 99999, 1) AS racine
	WHERE racine.value < LEN(StringData.DayData);


	---------------------
	-- Phase 1 solving --
	---------------------
	WITH Phase1Data AS 
	(
		SELECT target
			, CASE target 
				WHEN 'r' THEN 1
				WHEN 'o' THEN 2
				WHEN 'y' THEN 3
				WHEN 'g' THEN 4
				WHEN 'b' THEN 5
				WHEN 'v' THEN 6
			  END AS iValue
			, ordre
		FROM #splits
	), StepData AS
	(
		SELECT ordre
			, target
			, iValue
			, LAG(iValue, 1, 1) OVER(ORDER BY ordre) as last_iValue
			, (5 + iValue - LAG(iValue, 1, 1) OVER(ORDER BY ordre))%6 +1 as distance
		FROM Phase1Data
	)
	SELECT *
		, SUM(distance) OVER(ORDER BY ordre)
	FROM StepData
	ORDER BY ordre;
	
	-----------------------
	---- Phase 2 solving --
	-----------------------
	WITH Phase2Data AS 
	(
		SELECT target
			, CASE target 
				WHEN 'r' THEN 1
				WHEN 'o' THEN 2
				WHEN 'y' THEN 3
				WHEN 'g' THEN 4
				WHEN 'b' THEN 5
				WHEN 'v' THEN 6
			  END AS iValue
			, ROW_NUMBER() OVER(ORDER BY CASE target WHEN 'r' THEN 1 WHEN 'o' THEN 6 WHEN 'y' THEN 5 WHEN 'g' THEN 4 WHEN 'b' THEN 3 WHEN 'v' THEN 2 END, ordre) AS ordre
		FROM #splits
	), StepData AS
	(
		SELECT ordre
			, target
			, iValue
			, LAG(iValue, 1, 1) OVER(ORDER BY ordre) as last_iValue
			, (5 + iValue - LAG(iValue, 1, 1) OVER(ORDER BY ordre))%6 +1 as distance
		FROM Phase2Data
	)
	SELECT *
		, SUM(distance) OVER(ORDER BY ordre)
	FROM StepData
	ORDER BY ordre;
END