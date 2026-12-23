-- Adds server-side authorization to SP_UpdatePRApprovalStatusV200.
-- Previously this SP trusted whatever @app_role/@app_status/@prno the
-- caller sent, with no check on WHO was calling it — enforcement was
-- client-side only (which buttons were enabled). This adds:
--   - @acting_empcode: who is actually performing the approve/reject
--   - @result OUTPUT: 1 = authorized and applied, 0 = blocked (unknown PR,
--     or acting_empcode is neither the rightful approver for this role
--     nor an active delegate of theirs)
-- The authorization check applies only to @app_role IN (1,2,3) — the
-- actual approval roles (Section Head / MGR / MD). @app_role = 7 (Owner
-- Cancel) is untouched, same as before.
-- When a delegate acts on someone's behalf, a note is appended to the
-- remark column being written, e.g. "(Approved by delegate: X on behalf
-- of Y)" — this is the only audit trail; no new columns were added.
-- Also records the delegate in appActEmp/appActEmp2/countActEmp/authActEmp (NULL when the
-- assigned approver acts) so signatures show who actually approved.
-- Run Sql/AddActingEmp_PRHeader.sql first.
-- All other logic below is the same as Alter_SP_UpdatePRApprovalStatusV200_AddDelegate.sql.
-- Run this AFTER Sql/Create_Table_ApprovalDelegate.sql.
CREATE OR ALTER PROCEDURE [dbo].[SP_UpdatePRApprovalStatusV200]
 @prno VARCHAR(50),
 @person INT = null,
 @app_role INT,
 @app_status INT,
 @approval_remark nvarchar(512) = NULL,
 @acting_empcode VARCHAR(15) = NULL,
 @result INT OUTPUT

AS

BEGIN
 SET NOCOUNT ON;
 SET @result = 0;

 DECLARE @PRE_UDPPRID UNIQUEIDENTIFIER;
 SELECT @PRE_UDPPRID = id FROM PRHeader WHERE prno = @prno; --S03434-25080701
 --SELECT * FROM PRHeader

 IF @PRE_UDPPRID IS NULL
  BEGIN
   RETURN;
  END

 DECLARE @ownerEmp VARCHAR(15);
 DECLARE @finalRemark NVARCHAR(512);
 DECLARE @actEmp VARCHAR(15); -- set only when a delegate (not the assigned approver) acts
 SET @finalRemark = @approval_remark;

 -- Authorization check (Section Head / MGR / MD only; Owner Cancel is role 7, untouched)
 IF @app_role IN (1, 2, 3)
  BEGIN
   IF @app_role = 1
    BEGIN
     IF @person = 2
      SELECT @ownerEmp = appEmp2 FROM PRHeader WHERE id = @PRE_UDPPRID;
     ELSE
      SELECT @ownerEmp = appEmp FROM PRHeader WHERE id = @PRE_UDPPRID;
    END
   ELSE IF @app_role = 2
    SELECT @ownerEmp = countEmp FROM PRHeader WHERE id = @PRE_UDPPRID;
   ELSE IF @app_role = 3
    SELECT @ownerEmp = authEmp FROM PRHeader WHERE id = @PRE_UDPPRID;

   IF @acting_empcode IS NULL OR @ownerEmp IS NULL OR @ownerEmp = '' OR NOT (
       @acting_empcode = @ownerEmp
       OR EXISTS (
         SELECT 1 FROM [dbo].[ApprovalDelegate]
         WHERE delegator_empcode = @ownerEmp
           AND delegate_empcode = @acting_empcode
           AND is_active = 1
           AND CAST(GETDATE() AS DATE) BETWEEN start_dt AND end_dt
       )
     )
    BEGIN
     RETURN; -- not authorized, @result stays 0
    END

   IF @acting_empcode <> @ownerEmp
    BEGIN
     SET @finalRemark = ISNULL(@approval_remark, '') + ' (Approved by delegate: '
       + ISNULL([dbo].[FUNC_GetEmpFName](@acting_empcode), @acting_empcode) + ' on behalf of '
       + ISNULL([dbo].[FUNC_GetEmpFName](@ownerEmp), @ownerEmp) + ')';
     SET @actEmp = @acting_empcode;
    END
  END

 DECLARE @PRFlag INT;
 DECLARE @appFlag INT;
 DECLARE @countFlag INT;
 IF @app_status = 9
  BEGIN
   SET @PRFlag = 9;
   SET @appFlag = 0;
   SET @countFlag = 0;
  END
 ELSE
  BEGIN
   SET @PRFlag = 2;
   SET @appFlag = 1;
   SET @countFlag = 1;
  END

 IF @app_role = 7 -- Owner
  BEGIN
   IF @app_status = 7
    BEGIN
     UPDATE PRHeader SET prstatus = 7, appFlag = 0, appFlag2 = 0, countFlag = 0, authFlag = 0, countDate = GETDATE(), flagm_proc = 0, update_dt = GETDATE()  WHERE id = @PRE_UDPPRID;
    END
  END
 ELSE IF @app_role = 1 -- Approval
  BEGIN
   IF @person IS NULL
    BEGIN
     IF @app_status = 9
      BEGIN
       UPDATE PRHeader SET prstatus = 0, appFlag = 0, appDate = GETDATE(), appFlag2 = 0, appDate2 = GETDATE(), flagm_proc = 0, update_dt = GETDATE(), remarkEmp = @finalRemark, appActEmp = @actEmp WHERE id = @PRE_UDPPRID;
      END
     ELSE
      BEGIN
       UPDATE PRHeader SET prstatus = @PRFlag, appFlag = @app_status, appDate = GETDATE(), update_dt = GETDATE(), remarkEmp = @finalRemark, appActEmp = @actEmp WHERE id = @PRE_UDPPRID;
      END
    END
   ELSE
    BEGIN
     IF @app_status = 1 AND @person = 1
      BEGIN
       UPDATE PRHeader SET prstatus = @PRFlag, appFlag = @app_status, appDate = GETDATE(), update_dt = GETDATE(), remarkEmp = @finalRemark, appActEmp = @actEmp WHERE id = @PRE_UDPPRID;
      END
     ELSE IF @app_status = 1 AND @person = 2
      BEGIN
       UPDATE PRHeader SET prstatus = @PRFlag, appFlag2 = @app_status, appDate2 = GETDATE(), update_dt = GETDATE(), remarkEmp2 = @finalRemark, appActEmp2 = @actEmp WHERE id = @PRE_UDPPRID;
      END
    END
  END
 ELSE IF @app_role = 2 -- MGR
  BEGIN
   IF @app_status = 9
    BEGIN
     UPDATE PRHeader SET prstatus = 0, appFlag = 0, appFlag2 = 0, countFlag = 0, countDate = GETDATE(), flagm_proc = 0, update_dt = GETDATE(), remarkCount = @finalRemark , countActEmp = @actEmp WHERE id = @PRE_UDPPRID;
    END
   ELSE
    BEGIN
     UPDATE PRHeader SET prstatus = @PRFlag, appFlag = @appFlag, countFlag = @app_status, countDate = GETDATE(), update_dt = GETDATE(), remarkCount = @finalRemark , countActEmp = @actEmp WHERE id = @PRE_UDPPRID;
    END
  END
 ELSE IF @app_role = 3 -- MD
  BEGIN
   IF @app_status = 9
    BEGIN
     UPDATE PRHeader SET prstatus = 0, appFlag = 0, appFlag2 = 0, countFlag = 0, authFlag = 0, countDate = GETDATE(), flagm_proc = 0, update_dt = GETDATE(), remarkAuth = @finalRemark , authActEmp = @actEmp WHERE id = @PRE_UDPPRID;
    END
   ELSE
    BEGIN
     UPDATE PRHeader SET prstatus = @PRFlag, appFlag=@appFlag, countFlag=@countFlag, authFlag = @app_status, authDate = GETDATE(), update_dt = GETDATE(), remarkAuth = @finalRemark , authActEmp = @actEmp WHERE id = @PRE_UDPPRID;
    END
  END

 SET @result = 1;
END

--exec [SP_UpdatePRApprovalStatusV200] '420-251208001',
