-- Records who actually clicked Approve/Reject when a delegate acted on behalf
-- of the assigned approver (NULL = the assigned approver acted themselves).
-- Used so PRApproval / PR print show the acting person's signature.
-- Run BEFORE Alter_SP_UpdatePRApprovalStatusV200_ActingEmp.sql and Alter_SP_GetPRDocno_AddActingEmp.sql.
USE [BT_PROCURE]
GO

IF COL_LENGTH('dbo.PRHeader', 'appActEmp') IS NULL
    ALTER TABLE [dbo].[PRHeader] ADD [appActEmp] VARCHAR(15) NULL
IF COL_LENGTH('dbo.PRHeader', 'appActEmp2') IS NULL
    ALTER TABLE [dbo].[PRHeader] ADD [appActEmp2] VARCHAR(15) NULL
IF COL_LENGTH('dbo.PRHeader', 'countActEmp') IS NULL
    ALTER TABLE [dbo].[PRHeader] ADD [countActEmp] VARCHAR(15) NULL
IF COL_LENGTH('dbo.PRHeader', 'authActEmp') IS NULL
    ALTER TABLE [dbo].[PRHeader] ADD [authActEmp] VARCHAR(15) NULL
GO
