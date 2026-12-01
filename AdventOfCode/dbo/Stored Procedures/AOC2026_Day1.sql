CREATE   PROCEDURE dbo.[AOC2026_Day1]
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
	EXEC usp_RetrieveData @Year=2026, @Day=1, @Type=@Type;
	
	INSERT INTO @StringData
	EXEC usp_RetrieveData @Year=2026, @Day=1, @Type=@Type;

	SELECT split.value
	INTO #splits
	FROM @StringData as StringData
	CROSS APPLY STRING_SPLIT(StringData.DayData, CHAR(10), 0) as split
	WHERE split.value <> '';

	---------------------
	-- Phase 1 solving --
	---------------------
	WITH Phase1Data AS 
	(
		SELECT value
			, TRY_CAST(value AS INT) AS iValue
			, COUNT(value) as cnt
		FROM #splits
		GROUP BY value
	)
	SELECT TOP (3) iValue
		, cnt
	FROM Phase1Data
	ORDER BY cnt DESC;
	
	-----------------------
	---- Phase 2 solving --
	-----------------------
	--WITH Phase2Data AS
	--(
	--	SELECT value
	--		, iValue
	--		, ordinal
	--		, (500000 + SUM(iValue) OVER(ORDER BY ordinal)) AS runningSum
	--		, (500000 + SUM(iValue) OVER(ORDER BY ordinal)) / 100 AS turns
	--		, (500000 + SUM(iValue) OVER(ORDER BY ordinal)) % 100 AS position
	--	FROM #numSplits
	--), 
	--ExtendedPhase2Data AS
	--(
	--	SELECT *
	--		, LAG(runningSum, 1) OVER(ORDER BY ordinal) AS LastRunningSum
	--		, LAG(position, 1) OVER(ORDER BY ordinal) AS LastPosition
	--		, LAG(turns, 1) OVER(ORDER BY ordinal) AS LastTurns
	--	FROM Phase2Data
	--)
	--SELECT value, ordinal, runningSum, turns, CASE WHEN position = 0 THEN position END AS position
	--	, SUM(CASE WHEN position = 0 AND iValue < 0 THEN 1 ELSE 0 END + 
	--      CASE WHEN LastPosition = 0 AND iValue < 0 THEN -1 ELSE 0 END + 
	--	  ABS(turns - LastTurns)) OVER(ORDER BY ordinal) AS Clicks
	--FROM ExtendedPhase2Data;
END