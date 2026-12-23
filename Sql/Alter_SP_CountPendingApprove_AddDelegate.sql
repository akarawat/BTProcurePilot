-- Pending-approval badge (menu / ALL REQUEST) now also counts PRs waiting on an
-- approver who has an active delegation to @emp_code.
-- Run AFTER Sql/Create_Table_ApprovalDelegate.sql.
-- =============================================
-- Author:  <Author,,Name>
-- Create date: <Create Date,,>
-- Description: <Description,,>
-- =============================================
CREATE OR ALTER PROCEDURE [dbo].[SP_CountPendingApprove]
    @emp_code VARCHAR(20),
 @PendCount int = 0 output
AS
BEGIN
    SET NOCOUNT ON;

    -- people @emp_code is covering today
    DECLARE @covering TABLE (empcode VARCHAR(15) PRIMARY KEY);
    INSERT INTO @covering (empcode)
    SELECT DISTINCT delegator_empcode
    FROM dbo.ApprovalDelegate
    WHERE delegate_empcode = @emp_code AND is_active = 1
      AND CAST(GETDATE() AS DATE) BETWEEN start_dt AND end_dt;

    SELECT @PendCount = COUNT(*)
    FROM dbo.PRHeader
    WHERE
    (
        ((appEmp   = @emp_code OR appEmp   IN (SELECT empcode FROM @covering)) AND ISNULL(appFlag, 0) = 0)
        OR
        ((appEmp2  = @emp_code OR appEmp2  IN (SELECT empcode FROM @covering)) AND ISNULL(appFlag2, 0) = 0)
        OR
        ((countEmp = @emp_code OR countEmp IN (SELECT empcode FROM @covering)) AND ISNULL(countFlag, 0) = 0)
        OR
        ((authEmp  = @emp_code OR authEmp  IN (SELECT empcode FROM @covering)) AND ISNULL(authFlag, 0) = 0)
    )
    AND prstatus NOT IN (0,5,6,7);  -- Draft / Reject / Cancel
END
