-- Adds an optional create_dt range to SP_GetProcureRPTOut so the ProcureReport
-- summary cards can follow the date range selected on the page.
-- @dt_st/@dt_en default to NULL = all PRs (previous behaviour).
-- Counting rules are otherwise unchanged from the current SP.
-- Run together with Sql/Alter_SP_GetProcureAllPR_AddDateRange.sql, BEFORE deploying the code.
-- =============================================
-- Author:  <Author,,Name>
-- Create date: <Create Date,,>
-- Description: <Description,,>
-- =============================================
CREATE OR ALTER PROCEDURE [dbo].[SP_GetProcureRPTOut]
 @submited INT OUTPUT,
 @inprocess INT OUTPUT,
 @procure_rec INT OUTPUT,
 @all_pr INT OUTPUT,
 @completed INT OUTPUT,
 @rfqcount INT = null OUTPUT,
 @rfqcount_quo INT = null OUTPUT,
 @dt_st DATE = NULL,
 @dt_en DATE = NULL
AS
BEGIN
 SET NOCOUNT ON;
 select @submited = count(1) from PRHeader where prstatus = 1 and (purpose_type != 3)
  and (@dt_st IS NULL OR create_dt >= @dt_st) and (@dt_en IS NULL OR create_dt < DATEADD(DAY, 1, @dt_en));
 select @inprocess = count(1) from PRHeader
  where (prstatus != 7 OR prstatus != 9)
  AND prstatus NOT IN (1, 10)
  and (purpose_type != 3)
  and (@dt_st IS NULL OR create_dt >= @dt_st) and (@dt_en IS NULL OR create_dt < DATEADD(DAY, 1, @dt_en));
 select @procure_rec = count(1) from PRHeader
  where (codelog = 202 AND prstatus = 10)
  and (pr_recvdt IS NOT NULL AND pr_recvpono IS NULL)
  and (@dt_st IS NULL OR create_dt >= @dt_st) and (@dt_en IS NULL OR create_dt < DATEADD(DAY, 1, @dt_en));

 set @all_pr = (@submited+@inprocess+@procure_rec);
 set @completed = (@submited+@inprocess+@procure_rec);
 select @completed = count(1) from PRHeader
  where (codelog = 202 AND prstatus = 10)
  and (pr_recvpono != NULL OR pr_recvpono != '')
  and (@dt_st IS NULL OR create_dt >= @dt_st) and (@dt_en IS NULL OR create_dt < DATEADD(DAY, 1, @dt_en));
 select @rfqcount= count(1) from PRHeader where (prstatus <> 7 and purpose_type = 3)
  and (@dt_st IS NULL OR create_dt >= @dt_st) and (@dt_en IS NULL OR create_dt < DATEADD(DAY, 1, @dt_en));
 select @rfqcount_quo= count(1) from PRHeader where prstatus <> 7 and purpose_type = 3 and quo_return = 1
  and (@dt_st IS NULL OR create_dt >= @dt_st) and (@dt_en IS NULL OR create_dt < DATEADD(DAY, 1, @dt_en));
END
