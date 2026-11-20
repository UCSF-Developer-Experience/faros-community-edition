-- compute_Application: dst 0.22.37 converters send { name, platform } with no uid, so the key moves from
-- pkey(uid) to pkey(name, platform). Existing ids (old pkey(uid)) are remapped in the three referencing tables.
-- FK names verified on the live DB (S21). Seed rows have NULL platform, so their new ids look like 'api-service|'.

alter table "cicd_Deployment" drop constraint "cicd_Deployment_application_fkey";
alter table "compute_ApplicationSource" drop constraint "compute_ApplicationSource_application_fkey";
alter table "ims_IncidentApplicationImpact" drop constraint "ims_IncidentApplicationImpact_application_fkey";

create temp table app_id_map as
  select id as old_id, pkey(name, platform) as new_id from "compute_Application";

alter table "compute_Application" drop column id;
alter table "compute_Application" add column id text generated always as (pkey(name, platform)) stored primary key;
alter table "compute_Application" alter column uid drop not null;
comment on column "compute_Application".id is 'generated';

update "cicd_Deployment" t set application = m.new_id from app_id_map m where t.application = m.old_id;
update "compute_ApplicationSource" t set application = m.new_id from app_id_map m where t.application = m.old_id;
update "ims_IncidentApplicationImpact" t set application = m.new_id from app_id_map m where t.application = m.old_id;

alter table "cicd_Deployment" add constraint "cicd_Deployment_application_fkey" foreign key (application) references "compute_Application"(id);
alter table "compute_ApplicationSource" add constraint "compute_ApplicationSource_application_fkey" foreign key (application) references "compute_Application"(id);
alter table "ims_IncidentApplicationImpact" add constraint "ims_IncidentApplicationImpact_application_fkey" foreign key (application) references "compute_Application"(id);
