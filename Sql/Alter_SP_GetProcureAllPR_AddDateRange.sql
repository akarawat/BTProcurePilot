-- Adds an optional date range (on PRHeader.create_dt) to SP_GetProcureAllPR so
-- ProcureReport can load one period instead of every PR. Both params default to
-- NULL = no filter, so other callers (Approval Complete Report, Procure Dashboard,
-- Revision Tracking) behave exactly as before.
-- Based on Alter_SP_GetProcureAllPR_AddRevisionDt.sql (keeps revision_no/revision_dt_txt).
-- =============================================
-- Author:  <Author,,Name>
-- Create date: <Create Date,,>
-- Description: <Description,,>
-- =============================================

ALTER PROCEDURE [dbo].[SP_GetProcureAllPR]
 @dt_st DATE = NULL,
 @dt_en DATE = NULL
AS
BEGIN
 SET NOCOUNT ON;
 select codelog,
 prstatus,
 [dbo].[FUNC_MSGPRStatusWithPO](codelog, prstatus, pr_recvpono) as prstatus_txt,
 CASE WHEN (projectno = '' OR projectno IS NULL OR projectno = '-') THEN ''
 ELSE concat('[', projectno, '] ', [dbo].[FUNC_GetProjName](projectno))  END AS projectno,
 prno,
 ISNULL(format(approx_dt,'dd/MM/yyyy'), '') as approx_dt_txt,
 ISNULL(format(update_dt,'dd/MM/yyyy'), '') as update_dt_txt,
 [dbo].[FUNC_GetEmpFName](empcode) as empcode_txt,
 pr_reason,
 ISNULL(format(pr_recvdt,'dd/MM/yyyy'), '') as pr_recvdt_txt,
 pr_recvpono,
 reqDepCode,
 ISNULL(format(create_dt,'dd/MM/yyyy'), '') as create_dt_txt,
 procure_remark,
 purpose_type,
 create_dt
 ,
 CASE WHEN (LEN(appEmp) <> 0 AND appFlag = 0) THEN 'Pending'
  WHEN (LEN(appEmp) <> 0 AND appFlag = 1) THEN 'Approved'
 ELSE '' END as appEmp_txt,

 CASE WHEN (LEN(appEmp2) <> 0 AND appFlag2 = 0) THEN 'Pending'
  WHEN (LEN(appEmp2) <> 0 AND appFlag2 = 1) THEN 'Approved'
 ELSE '' END as appEmp2_txt,

 CASE WHEN (LEN(countEmp) <> 0 AND countFlag = 0) THEN 'Pending'
  WHEN (LEN(countEmp) <> 0 AND countFlag = 1) THEN 'Approved'
 ELSE '' END as countFlag_txt,

 CASE WHEN (LEN(authEmp) <> 0 AND authFlag = 0) THEN 'Pending'
  WHEN (LEN(authEmp) <> 0 AND authFlag = 1) THEN 'Approved'
 ELSE '' END as authEmp_txt
 , [dbo].[FUNC_SUMTotalDetail](id,1) as total_disc
 , [dbo].[FUNC_SUMTotalDetail](id,2) as total_exp
 , prcurrency
 , ISNULL(revision_no, 0) as revision_no
 , ISNULL(format(revision_dt, 'dd/MM/yyyy'), '') as revision_dt_txt
 from PRHeader
 where prstatus != 7
 and (@dt_st IS NULL OR create_dt >= @dt_st)
 and (@dt_en IS NULL OR create_dt < DATEADD(DAY, 1, @dt_en))
 order by update_dt desc;

END
