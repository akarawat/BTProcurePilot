-- CRUD procedures for the ApprovalDelegate admin page.
-- Run this AFTER Sql/Create_Table_ApprovalDelegate.sql.
USE [BT_PROCURE]
GO

CREATE OR ALTER PROCEDURE [dbo].[SP_GetApprovalDelegate]
AS
BEGIN
  SET NOCOUNT ON;
  SELECT
    id,
    delegator_empcode,
    [dbo].[FUNC_GetEmpFName](delegator_empcode) as delegator_name,
    delegate_empcode,
    [dbo].[FUNC_GetEmpFName](delegate_empcode) as delegate_name,
    start_dt,
    format(start_dt, 'dd/MM/yyyy') as start_dt_txt,
    end_dt,
    format(end_dt, 'dd/MM/yyyy') as end_dt_txt,
    remark,
    is_active,
    create_by,
    create_dt,
    format(create_dt, 'dd/MM/yyyy HH:mm') as create_dt_txt
  FROM [dbo].[ApprovalDelegate]
  ORDER BY create_dt DESC;
END
GO

CREATE OR ALTER PROCEDURE [dbo].[SP_InsApprovalDelegate]
  @delegator_empcode VARCHAR(15),
  @delegate_empcode VARCHAR(15),
  @start_dt DATE,
  @end_dt DATE,
  @remark NVARCHAR(255) = NULL,
  @create_by VARCHAR(15) = NULL
AS
BEGIN
  SET NOCOUNT ON;
  INSERT INTO [dbo].[ApprovalDelegate]
    (id, delegator_empcode, delegate_empcode, start_dt, end_dt, remark, is_active, create_by, create_dt)
  VALUES
    (NEWID(), @delegator_empcode, @delegate_empcode, @start_dt, @end_dt, @remark, 1, @create_by, GETDATE());
END
GO

CREATE OR ALTER PROCEDURE [dbo].[SP_UpdApprovalDelegate]
  @id UNIQUEIDENTIFIER,
  @delegator_empcode VARCHAR(15),
  @delegate_empcode VARCHAR(15),
  @start_dt DATE,
  @end_dt DATE,
  @remark NVARCHAR(255) = NULL,
  @is_active BIT = 1
AS
BEGIN
  SET NOCOUNT ON;
  UPDATE [dbo].[ApprovalDelegate] SET
    delegator_empcode = @delegator_empcode,
    delegate_empcode = @delegate_empcode,
    start_dt = @start_dt,
    end_dt = @end_dt,
    remark = @remark,
    is_active = @is_active
  WHERE id = @id;
END
GO

CREATE OR ALTER PROCEDURE [dbo].[SP_DelApprovalDelegate]
  @id UNIQUEIDENTIFIER
AS
BEGIN
  SET NOCOUNT ON;
  DELETE FROM [dbo].[ApprovalDelegate] WHERE id = @id;
END
GO
