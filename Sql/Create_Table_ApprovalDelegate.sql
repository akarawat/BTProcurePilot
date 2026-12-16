-- Approval delegation: lets one employee (delegate_empcode) approve on
-- behalf of another (delegator_empcode) for a fixed date range, e.g. while
-- the delegator is on leave. Not tied to a specific role (Section Head /
-- MGR / MD) or PR — covers whichever role(s) delegator_empcode happens to
-- hold, on any PR (existing or future), for the active date range.
USE [BT_PROCURE]
GO

CREATE TABLE [dbo].[ApprovalDelegate] (
    [id]                UNIQUEIDENTIFIER NOT NULL,
    [delegator_empcode] VARCHAR(15) NOT NULL,
    [delegate_empcode]  VARCHAR(15) NOT NULL,
    [start_dt]          DATE NOT NULL,
    [end_dt]            DATE NOT NULL,
    [remark]            NVARCHAR(255) NULL,
    [is_active]         BIT NOT NULL,
    [create_by]         VARCHAR(15) NULL,
    [create_dt]         DATETIME NOT NULL,
    CONSTRAINT [PK_ApprovalDelegate] PRIMARY KEY CLUSTERED ([id] ASC)
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[ApprovalDelegate] ADD CONSTRAINT [DF_ApprovalDelegate_id] DEFAULT (NEWID()) FOR [id]
GO

ALTER TABLE [dbo].[ApprovalDelegate] ADD CONSTRAINT [DF_ApprovalDelegate_is_active] DEFAULT ((1)) FOR [is_active]
GO

ALTER TABLE [dbo].[ApprovalDelegate] ADD CONSTRAINT [DF_ApprovalDelegate_create_dt] DEFAULT (GETDATE()) FOR [create_dt]
GO
