USE [Market]
GO

/****** Object:  Table [silver].[sys_section]    Script Date: 10/12/2026 01:34:48 م ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

create TABLE [silver].[dim_section](
	[classes] [smallint] NOT NULL,
	[section] [smallint] NOT NULL,
	[arabic_name] [varchar](50) NOT NULL,
	[english_name] [varchar](50) NOT NULL
) ON [PRIMARY]
GO


