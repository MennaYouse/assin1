--select * from [bronze].[erp_sys_branch]

--select * from [bronze].[erp_sys_section]


--create proc silver.dim_branch_import
--as 
--begin
--insert into silver.dim_branch
--(
--[branch],
--[branchtype],
--[arabic_name],
--[english_name]
--)
--select 
--isnull(nullif([branch], ''), 0) as [branch],
--isnull(nullif([branchtype], ''), 0) as [branchtype],
--isnull(nullif([a_name] , ''),'n/a') as [arabic_name],
--isnull(nullif([l_name] , ''),'n/a') as [english_name]
--from [bronze].[erp_sys_branch]
--end;



--create proc silver.dim_section_import
--as
--begin
--insert into silver.dim_section
--(
--[classes],
--[section],
--[arabic_name],
--[english_name]
--)
--select
--isnull(nullif([itemclass], ''), 0) as [itemclass],
--isnull(nullif([section], ''), 0) as [section],
--isnull(nullif([a_name], ''), 'n/a') as [arabic_name],
--isnull(nullif([l_name] , ''), 'n/a') as [english_name]
--from [bronze].[erp_sys_section]
--end;
--exec silver.dim_section_import

--select * from silver.dim_branch
--select * from silver.dim_section

--create or alter procedure silver.dim_section_cleanup
--as
--begin 
--truncate table silver.dim_section
--end
exec silver.dim_section_cleanup
exec silver.dim_section_import
exec gold.dim_section_merge

--drop table if exists gold.dim_section
--create table gold.dim_section (
--	[classes] [smallint] NOT NULL,
--	[section] [smallint] NOT NULL,
--	[arabic_name] [varchar](50) NOT NULL,
--	[english_name] [varchar](50) NOT NULL,
--	last_update datetime
--)

create or alter procedure gold.dim_section_merge
as
begin
      merge gold.dim_section as  target 
      using silver.dim_section as  source

      on target.[classes] = source.[classes]
      and target.[section] = source.[section]

      when matched and
      target.[arabic_name] <> source.[arabic_name] or
      target.[english_name] <> source.[english_name]
      then update set
      target.[arabic_name] = source.[arabic_name],
      target.[english_name] = source.[english_name],
      target.last_update = getdate()
      when not matched by target 
      then
      insert ([classes],[section],[arabic_name],[english_name],[last_update])
      values (source.[classes],source.[section],source.[arabic_name],source.[english_name],getdate());
   
end


--create or alter procedure silver.dim_branch_cleanup
--as
--begin 
--truncate table silver.dim_branch
--end


create or alter proc gold.dim_branch_merge
as 
begin
    merge gold.dim_branch as target
    using silver.dim_branch as source
    
    on target.branch = source.branch
    when matched and
    target.[branchtype] <> source.[branchtype]
    or
    target.[arabic_name] <> source.[arabic_name]
    or
    target.[english_name] <> source.[english_name]

    then update set
    target.[branchtype] = source.[branchtype],
    target.[arabic_name] = source.[arabic_name],
    target.[english_name] = source.[english_name],
    target.last_update = getdate()
    when not matched by target
    then
    insert ( branch ,[branchtype] ,[arabic_name] ,[english_name] ,last_update)
    values(source.branch ,source.[branchtype] ,source.[arabic_name] ,source.[english_name] ,getdate());
   
  end


exec silver.dim_branch_cleanup
exec silver.dim_branch_import
exec gold.dim_branch_merge

select * from silver.dim_branch
select * from gold.dim_branch


