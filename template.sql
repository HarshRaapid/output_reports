 
 --comment added 
 drop table output_report.tab;
 create table output_report.tab as 
  select 
 PM.NAME AS PROJECT_NAME,
  SUBSTRING_INDEX(dm.name, '_', 1) AS member_id,
        em.patient_birth_date AS member_dob,
        TIMESTAMPDIFF(YEAR, em.patient_birth_date,ed.encounter_actual_period_start ) AS age,
        em.patient_gender AS member_gender,
        dm.name as document_name,
        DATE(coalesce(esm.last_coding_date,esm.updated_date)) as completed_on,
        dm.patient_identifier AS member_id1,
        ed.encounter_actual_period_start AS dos,
        ed.encounter_practitioner_identifier npi ,
        ed.encounter_practitioner_first_name as provider_first_name,
        ed.encounter_practitioner_last_name as provider_last_name,
        ed.encounter_address_hospital_name as facility_name,
        ed.tin as tin,
        REPLACE(c.condition_code ,'.','') AS diag,
        c.is_suppressed, 
         c.is_auto_accept,
        vm.name as vt ,
         GROUP_CONCAT( DISTINCT CASE  WHEN  esc.standard_comment  = 'Other/Enter your own text' THEN ed.comment ELSE esc.standard_comment END SEPARATOR '; ')  AS COMMENT_FIELD,
        GROUP_CONCAT(DISTINCT de.evidence_text SEPARATOR '; ') as CONDITIONAL_EVIDENCE,
        MIN(page_no.document_page_no) AS CONDITION_EVIDENCE_PG,
        GROUP_CONCAT(DISTINCT de1.evidence_text SEPARATOR '; ') as MEAT_EVIDENCE,
        MIN(meat_page_no.document_page_no) AS MEAT_EVIDENCE_PG,
        ccc.justification as Justification,
        
        em.project_id
    FROM ra_audit_apigateway.encounter_mst em
    INNER JOIN 
    ra_audit_apigateway.document_mst dm ON dm.encounter_id = em.id
    INNER JOIN 
    ra_audit_apigateway.encounter_status_map esm ON esm.encounter_id = em.id
    INNER JOIN 
    ra_audit_apigateway.encounter_dos ed ON ed.encounter_id = em.id AND ed.process_id = (SELECT MAX(process_id) FROM ra_audit_apigateway.encounter_status_map WHERE encounter_id = em.id and encounter_status_id in(8,9))and ed.is_active=1
    LEFT JOIN 
    VISIT_TYPE_MST VM ON VM.ID =ED.visit_type_id
    INNER JOIN 
    ra_audit_apigateway.cm_code c ON c.encounter_dos_id = ed.id and ed.process_id=c.process_id
    LEFT JOIN
    ra_audit_apigateway.cm_code_hcc_group_map ch ON ch.cm_code_id = c.id
    LEFT JOIN 
    ra_audit_apigateway.cm_code_cms_hcc_v28_group_map chv on chv.cm_code_id=c.id
    LEFT JOIN 
    ra_audit_apigateway.cm_code_rxhcc_hcc_group_map CR ON cr.cm_code_id=c.id 
    LEFT JOIN
    ra_audit_apigateway.PROJECT_MST PM ON PM.ID=EM.PROJECT_ID
    LEFT JOIN 
    ra_audit_apigateway.encounter_dos_standard_comment esc on esc.encounter_dos_id =ed.id  and esc.encounter_id = em.id and esc.is_Active = 1
    LEFT JOIN 
    cm_code_meat_evidence_map ccem1 on ccem1.cm_code_id=c.id AND ccem1.is_active=1
    LEFT JOIN 
    document_evidence de1 on de1.id=ccem1.document_evidence_id and de1.is_Active = 1
    LEFT JOIN 
    cm_code_evidence_map ccem on ccem.cm_code_id = c.id and ccem.is_active = 1
    LEFT JOIN 
    document_evidence de on de.id=ccem.document_evidence_id and de.is_Active = 1
    LEFT JOIN 
    document_evidence_coordinates as page_no ON page_no.document_evidence_id  = de.id and page_no.is_active = 1
    LEFT JOIN 
    document_evidence_coordinates as meat_page_no ON meat_page_no.document_evidence_id  = de1.id and meat_page_no.is_active = 1
    LEFT JOIN 
    cm_code_combination_map ccc on ccc.cm_code_id = c.id and ccc.is_Active = 1
    LEFT JOIN 
    cm_code_comment ccmt on ccmt.cm_code_id = c.id and ccmt.is_Active = 1
    
    WHERE em.is_active = 1 
      AND ed.is_active = 1 
      AND dm.is_active = 1
      AND c.is_active = 1
      AND em.project_id in ( 883,884,916,917,918,919,944,945,946,947,948,949,950,951,952,953,954,955,956,957,958,959,960 ) 
      and encounter_status_id in (8,9)  
      and (ed.dos_status is null or ed.dos_status ='MISSING_CLAIM')
      and (c.status='Accepted' and (c.claim_status not in ('OVERCLAIMED') or c.claim_status is NULL))
      and (rxhcc_hcc_group_name is not null or hcc_group_name is not null or cms_hcc_v28_group_name is not null) and c.status='Accepted' 
      group by em.id,ed.encounter_actual_period_start,ed.encounter_practitioner_identifier,c.condition_code;



      drop table output_report.Accepted_dos;
create table output_report.Accepted_dos  AS 

select 
   distinct PM.NAME AS PROJECT_NAME,
      dm.patient_identifier AS member_id,
        ed.encounter_actual_period_start AS dos,
        ed.encounter_practitioner_identifier npi ,
        ed.encounter_practitioner_first_name as provider_first_name,
        ed.encounter_practitioner_last_name as provider_last_name,
        ed.encounter_address_hospital_name as facility_name,
        ed.tin as tin,
        vm.name as vt ,
        GROUP_CONCAT( DISTINCT CASE  WHEN  esc.standard_comment  = 'Other/Enter your own text' THEN ed.comment ELSE esc.standard_comment END SEPARATOR '; ')  AS COMMENT_FIELD
    FROM ra_audit_apigateway.encounter_mst em
    INNER JOIN ra_audit_apigateway.document_mst dm ON dm.encounter_id = em.id
    INNER JOIN ra_audit_apigateway.encounter_status_map esm ON esm.encounter_id = em.id
    INNER JOIN ra_audit_apigateway.encounter_dos ed ON ed.encounter_id = em.id AND ed.process_id = (SELECT MAX(process_id) FROM ra_audit_apigateway.encounter_status_map WHERE encounter_id = em.id and encounter_status_id in(8,9))and ed.is_active=1
    LEFT JOIN 
     VISIT_TYPE_MST VM ON VM.ID =ED.visit_type_id
     LEFT JOIN ra_audit_apigateway.encounter_dos_standard_comment esc on esc.encounter_dos_id =ed.id  and esc.encounter_id = em.id and esc.is_Active = 1
     
    LEFT JOIN
    ra_audit_apigateway.PROJECT_MST PM ON PM.ID=EM.PROJECT_ID

WHERE em.is_active = 1 
      AND ed.is_active = 1 
      AND dm.is_active = 1 
      AND em.project_id in ( 883,884,916,917,918,919,944,945,946,947,948,949,950,951,952,953,954,955,956,957,958,959,960 ) and encounter_status_id in (8,9)  and (ed.dos_status is null or ed.dos_status ='MISSING_CLAIM')  and ed.status='Accepted'
          group by ed.id;



          
drop table output_report.core_cal;
create table output_report.core_cal
 with claim_data as (  
   
     SELECT DISTINCT 
 PM.NAME AS PROJECT_NAME ,
        bm.Member_ID       AS MEMBER_ID,
        dm.name as document_name,
          em.patient_birth_date as MEMBER_DOB,
        TIMESTAMPDIFF(YEAR, em.patient_birth_date, CURDATE()) AS age,
        esm.id,dm.encounter_id,
        em.patient_gender as MEMBER_GENDER,
        DATE(coalesce(esm.last_coding_date,esm.updated_date)) as completed_on,
        bm.CLAIM_DOS_BEGIN  AS Dos,
                bm.Rendering_Provider_NPI Npi,
                 null as provider_first_name,
        null as provider_last_name,
        NULL as facility_name,
       null as tin,
                bm.DIAGNOSIS_code,

case when ad.dos is null then  'Indeterminate'
else 'delete' end as status,ad1.vt, ad1.comment_field,em.project_id
    FROM ra_audit_apigateway.encounter_mst em
    INNER JOIN ra_audit_apigateway.document_mst dm 
        ON em.id = dm.encounter_id
    INNER JOIN ra_audit_apigateway.encounter_status_map esm 
        ON esm.encounter_id = em.id
         AND esm.process_id = (SELECT MAX(process_id) FROM ra_audit_apigateway.encounter_status_map WHERE IS_ACTIVE=1 and encounter_id = em.id and encounter_status_id in(8,9) ) and esm.is_active=1
    INNER JOIN CLAIMS.la_blue_claims_p1_derived bm 
        ON bm.MEMBER_ID = dm.patient_identifier
    LEFT JOIN output_report.tab tb 
        ON bm.MEMBER_ID = tb.member_id
       AND bm.CLAIM_DOS_BEGIN = tb.dos
      AND bm.Diagnosis_Code = tb.diag
      and tb.npi= bm.rendering_provider_npi
Left join output_report.Accepted_dos ad 
on ad.member_id=bm.Member_ID
and ad.dos =bm.CLAIM_DOS_BEGIN
Left join output_report.Accepted_dos ad1
on ad1.member_id=bm.Member_ID
and ad1.dos =bm.CLAIM_DOS_BEGIN
and ad1.npi=bm.rendering_provider_npi
 

    LEFT JOIN
    ra_audit_apigateway.PROJECT_MST PM ON PM.ID=EM.PROJECT_ID

    WHERE em.project_id IN (  883,884,916,917,918,919,944,945,946,947,948,949,950,951,952,953,954,955,956,957,958,959,960 ) and em.is_active=1 
and esm.is_active=1
    --    AND (bm.V24_HCC1 IS NOT NULL 
    --    OR bm.V28_HCC1 IS NOT NULL 
    --    OR bm.V08_RX_HCC1 IS NOT NULL)
    --    AND COALESCE(bm.Rendering_Provider_NPI, bm.Attending_Provider_NPI) IS NOT NULL
    --    AND (bm.Place_Of_Service NOT IN ('81', '41', '42') or bm.Place_Of_Service IS NULL)
     
      AND tb.member_id IS NULL 
 ),
      all_data AS (
    SELECT distinct 
  PROJECT_NAME,
  tb.member_id,
  member_dob,
  age,
  member_gender,
  document_name,
  completed_on,

  dos,
  npi,
  provider_first_name,
  provider_last_name,
  facility_name,
  tin,
  diag,
  is_suppressed,
  is_auto_accept,
  vt,
  COMMENT_FIELD,
  CONDITIONAL_EVIDENCE,
  CONDITION_EVIDENCE_PG,
  MEAT_EVIDENCE,
  MEAT_EVIDENCE_PG,
  Justification,
  cm_code_comment,
  project_id,
         CASE WHEN   DIAGNOSIS_code IS NOT NULL THEN 'MATCH'
             WHEN bm.DIAGNOSIS_code IS NULL AND EXISTS (
            SELECT 1 
            FROM CLAIMS.la_blue_claims_p1_derived cr
            WHERE cr.member_id = tb.member_id
              AND tb.dos BETWEEN cr.CLAIM_DOS_BEGIN AND cr.CLAIM_DOS_END
        ) THEN 'ADD'
        ELSE 'UNLINKED' end as status
  FROM output_report.tab tb LEFT JOIN  
CLAIMS.la_blue_claims_p1_derived bm ON bm.Member_ID = tb.member_id 
and diag= bm.diagnosis_code    
    UNION 
    SELECT DISTINCT 
       PROJECT_NAME ,
        MEMBER_ID,
        member_dob,
  age,
  member_gender,
  document_name,
  completed_on,
   dos,
   npi,
   provider_first_name,
  provider_last_name,
  facility_name,
  tin,
   DIAGNOSIS_code,
   3,
   0,
   vt,
   comment_field,
   NULL as CONDITIONAL_EVIDENCE,
        NULL AS CONDITION_EVIDENCE_PG,
        NULL as MEAT_EVIDENCE,
        NULL AS MEAT_EVIDENCE_PG,
        NULL as Justification,NULL,
        project_id,
        status
        
       
    FROM 
Claim_data
),
ranked AS (
SELECT 
    *,
    ROW_NUMBER() OVER (
        PARTITION BY member_id, diag
        ORDER BY 
            CASE status 
                WHEN 'MATCH' THEN 1
                WHEN 'ADD' THEN 2
                WHEN 'UNLINKED' THEN 3
                WHEN 'INDETERMINATE' THEN 4
                WHEN 'DELETE' THEN 5
                ELSE 5
            END,
            is_suppressed ASC,
           
            CASE 
                WHEN npi IS NOT NULL THEN 1 
                ELSE 2 
            END,
            case when vt is not null then 1 
            ELSE 2 END,
             dos DESC
        ) AS rn
FROM all_data
)



select ROW_NUMBER() OVER (ORDER BY member_id) AS SNo, r.* from ranked r ;




drop table output_report.core_cal_hcc;
create table output_report.core_cal_hcc as (

select * from (select u.*, REPLACE(sq1.HCC1,'HCC','') as 'V24_HCC1',
     REPLACE(sq1.V28_HCC1,'HCC','') as 'V28_HCC1',
     Case when sq1.HCC1=sq1.HCC2 then null ELSE REPLACE(sq1.HCC2,'HCC','') END as 'V24_HCC2',
     Case when sq1.V28_HCC1=sq1.V28_HCC2 then null ELSE REPLACE(sq1.V28_HCC2,'HCC','') END as 'V28_HCC2',
     REPLACE(sq1.RXHCC1,'RXHCC','') AS 'V08_RX_HCC1',
     Case when sq1.RXHCC1=sq1.RXHCC2 then null ELSE  REPLACE(sq1.RXHCC2,'RXHCC','') END as 'V08_RX_HCC2' from (SELECT distinct SNo,Diagnosis_Code,
    MAX(CASE WHEN h24 is not null THEN h24 END) AS HCC1,
    MIN(CASE WHEN h24  is not null  THEN h24 END) AS HCC2,
    MAX(CASE WHEN h28 is not null THEN h28 END) AS V28_HCC1,
    MIN(CASE WHEN h28 is not null THEN h28 END) AS V28_HCC2, 
    MAX(CASE WHEN rx is not null THEN rx END) AS RXHCC1,
    MIN(CASE WHEN rx is not null THEN rx END) AS RXHCC2
  FROM
(select sh.SNo ,sh.diag Diagnosis_Code, COALESCE(h24_1.name,h25_1.name) h24 , coalesce(h28.hcc_group,h28_1.hcc_group) h28 ,COALESCE(r1.RxHCC,r.RxHCC) as rx
 from output_report.core_cal sh
left join hcc_rxhcc_mapping.hcc24 h24_1 ON h24_1.code =REPLACE(sh.diag,'.','') and (dos between "2023-10-01" and "2024-09-30")
left join hcc_rxhcc_mapping.hcc25 h25_1 ON h25_1.code =REPLACE(sh.diag,'.','') and (dos between "2024-10-01" and "2025-09-30")
left join hcc_rxhcc_mapping.hcc_v28_24 h28 ON h28.code = REPLACE(sh.diag,'.','') and (dos between "2023-10-01" and "2024-09-30")
left join hcc_rxhcc_mapping.hcc_v28_25 h28_1 ON h28_1.code = REPLACE(sh.diag,'.','') and (dos between "2024-10-01" and "2025-09-30")
left join hcc_rxhcc_mapping.icd_to_rxhcc_2023 r1 on r1.Diagnosis_Code = REPLACE(sh.diag,'.','') and (dos between "2023-10-01" and "2024-09-30")
left join hcc_rxhcc_mapping.rxhcc25 r on r.code =REPLACE(sh.diag,'.','') and (dos between "2024-10-01" and "2025-09-30") )b group by SNo)sq1
left join output_report.core_cal u on u.SNo = sq1.SNo)a 
) ;

drop table output_report.core_cal_hcc_normalized;
create table  output_report.core_cal_hcc_normalized as
select distinct SNo,PROJECT_NAME ,member_id,dos,vt,NPI,is_suppressed,diag,status, V24_HCC1,V28_HCC1, V08_RX_HCC1 from  output_report.core_cal_hcc
where  ( V24_HCC1 is not null or V28_HCC1 is not null or  V08_RX_HCC1 is not null)  and rn=1
union  
select distinct SNo,PROJECT_NAME ,member_id,dos,vt,NPI,is_suppressed,diag,status, V24_HCC2,V28_HCC2, V08_RX_HCC2 from  output_report.core_cal_hcc
where  ( V24_HCC2 is not null or V28_HCC2 is not null or  V08_RX_HCC2 is not null) and rn=1   order by 1 ;


CREATE INDEX idx_cchn_v24
ON output_report.core_cal_hcc_normalized (member_id, V24_HCC1, status);

CREATE INDEX idx_cchn_v28
ON output_report.core_cal_hcc_normalized (member_id, V28_HCC1, status);

CREATE INDEX idx_cchn_rx
ON output_report.core_cal_hcc_normalized (member_id, V08_RX_HCC1, status);

drop table output_report.core_cal_hcc_status;
create table output_report.core_cal_hcc_status as 
SELECT 
    SNo,PROJECT_NAME ,member_id,dos,vt,NPI,is_suppressed,diag,status,
    v24_hcc1,
    
    CASE 
       WHEN V24_HCC1 IS NULL  OR V24_HCC1  ='' THEN NULL
        -- When status are ADD, INDETERMINATE, UNLINKED, or DELETE and a MATCH is found
        WHEN status IN ('ADD', 'INDETERMINATE', 'UNLINKED', 'DELETE') 
             AND EXISTS (
                SELECT 1
                FROM output_report.core_cal_hcc_normalized fo
                WHERE fo. member_id= sq.member_id
                  AND fo.V24_HCC1 = sq.V24_HCC1
                  AND fo.status = 'MATCH'
             )
        THEN 'MATCH'

        -- When status are ADD or UNLINKED, and there exists a DELETE or INDETERMINATE result
        WHEN status IN ('ADD', 'UNLINKED') 
             AND EXISTS (
                SELECT 1
                FROM output_report.core_cal_hcc_normalized fo
                WHERE fo. member_id= sq.member_id
                  AND fo.V24_HCC1 = sq.V24_HCC1
                  AND fo.status IN ('DELETE', 'INDETERMINATE')
             )
        THEN 'MATCH'

        -- When status are UNLINKED and an ADD result is found
        WHEN status = 'UNLINKED' 
             AND EXISTS (
                SELECT 1
                FROM output_report.core_cal_hcc_normalized fo
                WHERE fo. member_id= sq.member_id
                  AND fo.V24_HCC1 = sq.V24_HCC1
                  AND fo.status = 'ADD'
             )
        THEN 'ADD'

        -- When status are INDETERMINATE or DELETE, and ADD or UNLINKED are found
        WHEN status IN ('INDETERMINATE', 'DELETE')
             AND EXISTS (
                SELECT 1
                FROM output_report.core_cal_hcc_normalized fo
                WHERE fo. member_id= sq.member_id
                  AND fo.V24_HCC1 = sq.V24_HCC1
                  AND fo.status IN ('ADD', 'UNLINKED')
             )
        THEN 'MATCH'

        -- When status are DELETE, and INDETERMINATE is found
        WHEN status = 'DELETE'
             AND EXISTS (
                SELECT 1
                FROM output_report.core_cal_hcc_normalized fo
                WHERE fo. member_id= sq.member_id
                  AND fo.V24_HCC1 = sq.V24_HCC1
                  AND fo.status = 'INDETERMINATE'
             )
        THEN 'INDETERMINATE'

        -- Default: Return the existing status value
        ELSE status
    END AS v24_status,
    V28_HCC1,
     CASE 
       WHEN V28_HCC1 IS NULL  OR V28_HCC1  ='' THEN NULL
        -- When status are ADD, INDETERMINATE, UNLINKED, or DELETE and a MATCH is found
        WHEN status IN ('ADD', 'INDETERMINATE', 'UNLINKED', 'DELETE') 
             AND EXISTS (
                SELECT 1
                FROM output_report.core_cal_hcc_normalized fo
                WHERE fo. member_id= sq.member_id
                  AND fo.V28_HCC1 = sq.V28_HCC1
                  AND fo.status = 'MATCH'
             )
        THEN 'MATCH'

        -- When status are ADD or UNLINKED, and there exists a DELETE or INDETERMINATE result
        WHEN status IN ('ADD', 'UNLINKED') 
             AND EXISTS (
                SELECT 1
                FROM output_report.core_cal_hcc_normalized fo
                WHERE fo. member_id= sq.member_id
                  AND fo.V28_HCC1 = sq.V28_HCC1
                  AND fo.status IN ('DELETE', 'INDETERMINATE')
             )
        THEN 'MATCH'

        -- When status are UNLINKED and an ADD result is found
        WHEN status = 'UNLINKED' 
             AND EXISTS (
                SELECT 1
                FROM output_report.core_cal_hcc_normalized fo
                WHERE fo. member_id= sq.member_id
                  AND fo.V28_HCC1 = sq.V28_HCC1
                  AND fo.status = 'ADD'
             )
        THEN 'ADD'

        -- When status are INDETERMINATE or DELETE, and ADD or UNLINKED are found
        WHEN status IN ('INDETERMINATE', 'DELETE')
             AND EXISTS (
                SELECT 1
                FROM output_report.core_cal_hcc_normalized fo
                WHERE fo. member_id= sq.member_id
                  AND fo.V28_HCC1 = sq.V28_HCC1
                  AND fo.status IN ('ADD', 'UNLINKED')
             )
        THEN 'MATCH'

        -- When status are DELETE, and INDETERMINATE is found
        WHEN status = 'DELETE'
             AND EXISTS (
                SELECT 1
                FROM output_report.core_cal_hcc_normalized fo
                WHERE fo. member_id= sq.member_id
                  AND fo.V28_HCC1 = sq.V28_HCC1
                  AND fo.status = 'INDETERMINATE'
             )
        THEN 'INDETERMINATE'

        -- Default: Return the existing status value
        ELSE status
    END AS V28_status,
    V08_RX_HCC1,
    CASE 
       WHEN V08_RX_HCC1 IS NULL  OR V08_RX_HCC1  ='' THEN NULL
        -- When status are ADD, INDETERMINATE, UNLINKED, or DELETE and a MATCH is found
        WHEN status IN ('ADD', 'INDETERMINATE', 'UNLINKED', 'DELETE') 
             AND EXISTS (
                SELECT 1
                FROM output_report.core_cal_hcc_normalized fo
                WHERE fo. member_id= sq.member_id
                  AND fo.V08_RX_HCC1 = sq.V08_RX_HCC1
                  AND fo.status = 'MATCH'
             )
        THEN 'MATCH'

        -- When status are ADD or UNLINKED, and there exists a DELETE or INDETERMINATE result
        WHEN status IN ('ADD', 'UNLINKED') 
             AND EXISTS (
                SELECT 1
                FROM output_report.core_cal_hcc_normalized fo
                WHERE fo. member_id= sq.member_id
                  AND fo.V08_RX_HCC1 = sq.V08_RX_HCC1
                  AND fo.status IN ('DELETE', 'INDETERMINATE')
             )
        THEN 'MATCH'

        -- When status are UNLINKED and an ADD result is found
        WHEN status = 'UNLINKED' 
             AND EXISTS (
                SELECT 1
                FROM output_report.core_cal_hcc_normalized fo
                WHERE fo. member_id= sq.member_id
                  AND fo.V08_RX_HCC1 = sq.V08_RX_HCC1
                  AND fo.status = 'ADD'
             )
        THEN 'ADD'

        -- When status are INDETERMINATE or DELETE, and ADD or UNLINKED are found
        WHEN status IN ('INDETERMINATE', 'DELETE')
             AND EXISTS (
                SELECT 1
                FROM output_report.core_cal_hcc_normalized fo
                WHERE fo. member_id= sq.member_id
                  AND fo.V08_RX_HCC1 = sq.V08_RX_HCC1
                  AND fo.status IN ('ADD', 'UNLINKED')
             )
        THEN 'MATCH'

        -- When status are DELETE, and INDETERMINATE is found
        WHEN status = 'DELETE'
             AND EXISTS (
                SELECT 1
                FROM output_report.core_cal_hcc_normalized fo
                WHERE fo. member_id= sq.member_id
                  AND fo.V08_RX_HCC1 = sq.V08_RX_HCC1
                  AND fo.status = 'INDETERMINATE'
             )
        THEN 'INDETERMINATE'

        -- Default: Return the existing status value
        ELSE status
    END AS RXHCC_STATUS
FROM output_report.core_cal_hcc_normalized  sq ;

CREATE INDEX idx_hcc_status_v24
ON output_report.core_cal_HCC_status (
    MEMBER_ID,
    v24_hcc1,
    V24_STATUS
);
CREATE INDEX idx_hcc_status_v28
ON output_report.core_cal_HCC_status (
    MEMBER_ID,
    v28_hcc1,
    V28_STATUS
);
CREATE INDEX idx_hcc_status_rx
ON output_report.core_cal_HCC_status (
    MEMBER_ID,
    v08_rx_hcc1,
    RXHCC_STATUS
);
drop table phase1_op;
create table phase1_op with core_cal_TRUMP as
(
SELECT 
    p.SNo,P.PROJECT_NAME ,p.member_id,p.dos,p.vt,p.NPI,p.is_suppressed,p.diag,p.status,
    p.v24_hcc1 AS V24_HCC,
    p.V24_STATUS,
    p.v28_hcc1 AS V28_HCC,
    p.V28_STATUS,
    p.v08_rx_hcc1 AS V08_RX_HCC,
    p.RXHCC_STATUS,

    -- Priority rankings
    CASE p.V24_STATUS
       WHEN 'MATCH' THEN 1
                       WHEN 'REPLACE' THEN 1
                       WHEN 'ADD' THEN 1
                       WHEN 'UNLINKED' THEN 1
                       WHEN 'INDETERMINATE' THEN 2
                       WHEN 'DELETE' THEN 3
                             ELSE 99
    END AS v24_priority,

    CASE p.V28_STATUS
        WHEN 'MATCH' THEN 1
                       WHEN 'REPLACE' THEN 1
                       WHEN 'ADD' THEN 1
                       WHEN 'UNLINKED' THEN 1
                       WHEN 'INDETERMINATE' THEN 2
                       WHEN 'DELETE' THEN 3
                             ELSE 99
    END AS v28_priority,

    CASE p.RXHCC_STATUS
         WHEN 'MATCH' THEN 1
         
                       WHEN 'REPLACE' THEN 1
                       WHEN 'ADD' THEN 1
                       WHEN 'UNLINKED' THEN 1
                       WHEN 'INDETERMINATE' THEN 2
                       WHEN 'DELETE' THEN 3
                             ELSE 99
                              END AS rx_priority,

    -- V24 HCC trump logic
    CASE 
        WHEN CONCAT('HCC', p.v24_hcc1) IN (SELECT exclude_hcc FROM reports_db.disease_hierarchy)
         AND EXISTS (
             SELECT 1
             FROM output_report.core_cal_HCC_status pm
             JOIN reports_db.disease_hierarchy ev 
               ON ev.exclude_hcc = CONCAT('HCC', p.v24_hcc1)
              AND ev.hcc = CONCAT('HCC', pm.v24_hcc1)
             WHERE pm.MEMBER_ID = p.MEMBER_ID
               AND (
                   CASE pm.V24_STATUS
                       WHEN 'MATCH' THEN 1
                       WHEN 'REPLACE' THEN 1
                       WHEN 'ADD' THEN 1
                       WHEN 'UNLINKED' THEN 1
                       WHEN 'INDETERMINATE' THEN 2
                       WHEN 'DELETE' THEN 3
                             ELSE 99
                   END
               ) <= (
                   CASE p.V24_STATUS
                       WHEN 'MATCH' THEN 1
                       WHEN 'REPLACE' THEN 1
                       WHEN 'ADD' THEN 1
                       WHEN 'UNLINKED' THEN 1
                       WHEN 'INDETERMINATE' THEN 2
                       WHEN 'DELETE' THEN 3
                       ELSE 99
                   END
               )
         )
        THEN NULL
        ELSE p.v24_hcc1
    END AS v24hcc1_t,

    CASE 
        WHEN CONCAT('HCC', p.v24_hcc1) IN (SELECT exclude_hcc FROM reports_db.disease_hierarchy)
         AND EXISTS (
             SELECT 1
             FROM output_report.core_cal_HCC_status pm
             JOIN reports_db.disease_hierarchy ev 
               ON ev.exclude_hcc = CONCAT('HCC', p.v24_hcc1)
              AND ev.hcc = CONCAT('HCC', pm.v24_hcc1)
             WHERE pm.MEMBER_ID = p.MEMBER_ID
         )
        THEN 1 ELSE 0
    END AS v24hcc1_initial_trump,

    -- V28 HCC trump logic
    CASE 
        WHEN CONCAT('HCC', p.v28_hcc1) IN (SELECT exclude_hcc FROM reports_db.v28_disease_hierarchy)
         AND EXISTS (
             SELECT 1
             FROM output_report.core_cal_HCC_status pm
             JOIN reports_db.v28_disease_hierarchy ev 
               ON ev.exclude_hcc = CONCAT('HCC', p.v28_hcc1)
              AND ev.hcc = CONCAT('HCC', pm.v28_hcc1)
             WHERE pm.MEMBER_ID = p.MEMBER_ID
               AND (
                   CASE pm.V28_STATUS
                       WHEN 'MATCH' THEN 1
                       WHEN 'REPLACE' THEN 1
                       WHEN 'ADD' THEN 1
                       WHEN 'UNLINKED' THEN 1
                       WHEN 'INDETERMINATE' THEN 2
                       WHEN 'DELETE' THEN 3
                             ELSE 99
                   END
               ) <= (
                   CASE p.V28_STATUS
                      WHEN 'MATCH' THEN 1
                       WHEN 'REPLACE' THEN 1
                       WHEN 'ADD' THEN 1
                       WHEN 'UNLINKED' THEN 1
                       WHEN 'INDETERMINATE' THEN 2
                       WHEN 'DELETE' THEN 3
                             ELSE 99
                   END
               )
         )
        THEN NULL
        ELSE p.v28_hcc1
    END AS v28hcc1_t,

    CASE 
        WHEN CONCAT('HCC', p.v28_hcc1) IN (SELECT exclude_hcc FROM reports_db.v28_disease_hierarchy)
         AND EXISTS (
             SELECT 1
             FROM output_report.core_cal_HCC_status pm
             JOIN reports_db.v28_disease_hierarchy ev 
               ON ev.exclude_hcc = CONCAT('HCC', p.v28_hcc1)
              AND ev.hcc = CONCAT('HCC', pm.v28_hcc1)
             WHERE pm.MEMBER_ID = p.MEMBER_ID
         )
        THEN 1 ELSE 0
    END AS v28hcc1_initial_trump,

    -- RXHCC trump logic
    CASE 
        WHEN CONCAT('RXHCC', p.v08_rx_hcc1) IN (SELECT exclude_rxhcc FROM reports_db.rxhcc_disease_hierarchy)
         AND EXISTS (
             SELECT 1
             FROM output_report.core_cal_HCC_status pm
             JOIN reports_db.rxhcc_disease_hierarchy ev 
               ON ev.exclude_rxhcc = CONCAT('RXHCC', p.v08_rx_hcc1)
              AND ev.rxhcc = CONCAT('RXHCC', pm.v08_rx_hcc1)
             WHERE pm.MEMBER_ID = p.MEMBER_ID
               AND (
                   CASE pm.RXHCC_STATUS
                       WHEN 'MATCH' THEN 1
                       WHEN 'REPLACE' THEN 1
                       WHEN 'ADD' THEN 1
                       WHEN 'UNLINKED' THEN 1
                       WHEN 'INDETERMINATE' THEN 2
                       WHEN 'DELETE' THEN 3
                             ELSE 99
                   END
               ) <= (
                   CASE p.RXHCC_STATUS
                      WHEN 'MATCH' THEN 1
                       WHEN 'REPLACE' THEN 1
                       WHEN 'ADD' THEN 1
                       WHEN 'UNLINKED' THEN 1
                       WHEN 'INDETERMINATE' THEN 2
                       WHEN 'DELETE' THEN 3
                             ELSE 99
                   END
               )
         )
        THEN NULL
        ELSE p.v08_rx_hcc1
    END AS rxhcc1_t,

    CASE 
        WHEN CONCAT('RXHCC', p.v08_rx_hcc1) IN (SELECT exclude_rxhcc FROM reports_db.rxhcc_disease_hierarchy)
         AND EXISTS (
             SELECT 1
             FROM output_report.core_cal_HCC_status pm
             JOIN reports_db.rxhcc_disease_hierarchy ev 
               ON ev.exclude_rxhcc = CONCAT('RXHCC', p.v08_rx_hcc1)
              AND ev.rxhcc = CONCAT('RXHCC', pm.v08_rx_hcc1)
             WHERE pm.MEMBER_ID = p.MEMBER_ID
         )
        THEN 1 ELSE 0
    END AS rxhcc1_initial_trump

FROM output_report.core_cal_HCC_status p),

hcc_counts as (
SELECT t.*,
	SUM(CASE WHEN v24hcc1_t IS NOT NULL THEN 1 ELSE 0 END +
           CASE WHEN v28hcc1_t IS NOT NULL THEN 1 ELSE 0 END +
           CASE WHEN rxhcc1_t IS NOT NULL THEN 1 ELSE 0 END
       ) OVER (PARTITION BY member_id,diag) AS hcc_count
FROM core_cal_TRUMP t ),

core_priority as (
select *,
	CASE 
	    WHEN v24hcc1_t IS NOT NULL 
	    THEN ROW_NUMBER() OVER (
		PARTITION BY member_id,v24hcc1_t 
		ORDER BY 
		    CASE 
		        WHEN status = 'MATCH' THEN 1
		        WHEN status = 'ADD' THEN 1
                WHEN status = 'UNLINKED' THEN 1
		        WHEN status = 'INDETERMINATE' THEN 2
                WHEN status = 'DELETE' THEN 5
		        ELSE 6
		    END,
           
            is_suppressed asc,
            CASE WHEN NPI IS NOT NULL THEN 1 ELSE 2 END,
            hcc_count desc,
		    dos DESC,
		    
            diag
		    
	    ) END AS hcc_rank,
	CASE 
	    WHEN v28hcc1_t IS NOT NULL 
	    THEN ROW_NUMBER() OVER (
		PARTITION BY member_id, v28hcc1_t 
		ORDER BY 
		    CASE 
		        WHEN status = 'MATCH' THEN 1
		        WHEN status = 'ADD' THEN 1
                WHEN status = 'UNLINKED' THEN 1
		        WHEN status = 'INDETERMINATE' THEN 2
                WHEN status = 'DELETE' THEN 5
		        ELSE 6
		    END,
       
            is_suppressed asc,
            CASE WHEN NPI IS NOT NULL THEN 1 ELSE 2 END,
            hcc_count desc,
		    dos DESC,
		    
            diag
	    ) END as v28hcc_rank,
	CASE 
	    WHEN rxhcc1_t IS NOT NULL 
	    THEN ROW_NUMBER() OVER (
		PARTITION BY member_id, rxhcc1_t 
		ORDER BY
        CASE  
		     WHEN status = 'MATCH' THEN 1
		        WHEN status = 'ADD' THEN 1
                WHEN status = 'UNLINKED' THEN 1
		        WHEN status = 'INDETERMINATE' THEN 2
                WHEN status = 'DELETE' THEN 5
		        ELSE 6
		    END,
            
            is_suppressed asc,
            CASE WHEN NPI IS NOT NULL THEN 1 ELSE 2 END,
            hcc_count desc,
		    dos DESC,
		    
            diag
	    ) END as rxhcc_rank
FROM hcc_counts)
select *  from core_priority 
where (hcc_rank =1 and  v24hcc1_t is not null  )or (v28hcc_rank =1 and v28hcc1_t is not null  )  or  (rxhcc_rank =1 and rxhcc1_t is not null  );

CREATE INDEX idx_core_cal_hcc_sno
ON output_report.core_cal_hcc (SNo);


ALTER TABLE output_report.core_cal_hcc  ADD COLUMN final_status VARCHAR(20);
CREATE INDEX idx_final_report_status_ranks ON output_report.core_cal_hcc (status, hcc_rank, v28hcc_rank, rxhcc_rank, SNo);

UPDATE output_report.core_cal_hcc  SET final_status = NULL;
UPDATE output_report.core_cal_hcc  SET final_status = 'Add' where SNo IN
(select Sno from phase1_op
where ((v24_status in ('Add') AND v24hcc1_t is not null and hcc_rank = 1) OR (V28_STATUS IN ('Add') and v28hcc1_t is not null and v28hcc_rank = 1) OR (RXHCC_STATUS IN ('Add') AND rxhcc1_t is not null and rxhcc_rank = 1) ));

UPDATE output_report.core_cal_hcc  SET final_status = 'Unlinked' where SNo IN
(select Sno from phase1_op
where ((v24_status in ('Unlinked') AND v24hcc1_t is not null and hcc_rank = 1) OR (V28_STATUS IN ('Unlinked') and v28hcc1_t is not null and v28hcc_rank = 1) OR (RXHCC_STATUS IN ('Unlinked') AND rxhcc1_t is not null and rxhcc_rank = 1) ));

UPDATE output_report.core_cal_hcc  SET final_status = 'Match' where SNo IN
(select Sno from phase1_op
where status = 'Match' and  (hcc_rank = 1 or v28hcc_rank = 1 or rxhcc_rank = 1)) and final_status is null;

UPDATE output_report.core_cal_hcc  SET final_status = 'Replace' where SNo IN
(select Sno from phase1_op
where status in ('Add','Unlinked') and  (hcc_rank = 1 or v28hcc_rank = 1 or rxhcc_rank = 1)) and final_status is null;

UPDATE output_report.core_cal_hcc  SET final_status = 'Indeterminate' where SNo IN
(select Sno from phase1_op
where status = 'Indeterminate' and (hcc_rank = 1 or v28hcc_rank = 1 or rxhcc_rank = 1)) and final_status is null;

UPDATE output_report.core_cal_hcc  SET final_status = 'Delete' where SNo IN
(select Sno from phase1_op
where status = 'Delete' and (hcc_rank = 1 or v28hcc_rank = 1 or rxhcc_rank = 1)) and final_status is null;

UPDATE output_report.core_cal_hcc  SET final_status = 'Suppressed' where final_status is NULL;

UPDATE output_report.core_cal_hcc  SET final_status = 'Match' where final_status = 'Replace';

alter table output_report.core_cal_hcc modify column is_auto_accept varchar(15);
UPDATE output_report.core_cal_hcc  SET is_auto_accept='Y' where final_status2 = 'Suppressed' and  status not in ('Delete','Indeterminate');
UPDATE output_report.core_cal_hcc  SET is_auto_accept=null where is_auto_accept <> 'Y';
UPDATE output_report.core_cal_hcc  SET is_suppressed='Y' where FINAL_STATUS2='Suppressed';
UPDATE output_report.core_cal_hcc  SET is_suppressed=NULL where is_suppressed='Y';







drop table phase1_op_final;
CREATE TABLE phase1_op_final AS
SELECT
project_name ,
    DATE_FORMAT(completed_on, '%m/%d/%Y')           AS "Completed On",
    COALESCE(LA.CLAIM_ID, LA1.CLAIM_ID)              AS "Claim ID",
    COALESCE(LA.CLAIM_TYPE, LA1.CLAIM_TYPE)          AS "Claim Type",

    CJ.member_id                                    AS "Member ID",
    COALESCE(L1.MEMBER_LAST_NAME, L2.MEMBER_LAST_NAME)
                                                    AS "Member Last Name",
    COALESCE(L1.MEMBER_FIRST_NAME, L2.MEMBER_FIRST_NAME)
                                                    AS "Member First Name",

    DATE_FORMAT(CJ.member_dob, '%m/%d/%Y')          AS "DOB",
    CJ.age                                          AS "Age",
    CJ.member_gender                                AS "Gender",

    vt                                              AS "Visit Type",

    DATE_FORMAT(dos, '%m/%d/%Y')                    AS "From DOS",
    DATE_FORMAT(dos, '%m/%d/%Y')                    AS "To DOS",

    npi                                             AS "Rendering Provider NPI",
    coalesce(provider_last_name    ,la.RENDERING_PROVIDER_LAST_NAME ,la1.RENDERING_PROVIDER_LAST_NAME)        AS "Rendering Provider Last Name",
    coalesce(provider_first_name    , la.RENDERING_PROVIDER_first_NAME ,la1.RENDERING_PROVIDER_first_NAME)     AS "Rendering Provider First Name",
    NULL                                            AS "Rendering Provider Address",
    tin                                             AS "Rendering Provider TIN",

    COALESCE(LA.BILLING_PROVIDER_NPI, LA1.BILLING_PROVIDER_NPI)
                                                    AS "Billing Provider NPI",
    COALESCE(LA.BILLING_PROVIDER_LAST_NAME, LA1.BILLING_PROVIDER_LAST_NAME)
                                                    AS "Billing Provider Last Name",
    COALESCE(LA.BILLING_PROVIDER_FIRST_NAME, LA1.BILLING_PROVIDER_FIRST_NAME)
                                                    AS "Billing Provider First Name",
    NULL                                            AS "Billing Provider Address",
    COALESCE(LA.BILLING_PROVIDER_TIN, LA1.BILLING_PROVIDER_TIN)
                                                    AS "Billing Provider TIN",

    COMMENT_FIELD                                   AS "Comment Field 1",
    NULL                                            AS "Comment Field 2",

    diag                                            AS "Diag",
    V24_HCC1                                        AS "V24 HCC1",
    V24_HCC2                                        AS "V24 HCC2",
    V28_HCC1                                        AS "V28 HCC1",
    V28_HCC2                                        AS "V28 HCC2",
    V08_RX_HCC1                                     AS "V08 RX HCC1",
    V08_RX_HCC2                                     AS "V08 RX HCC2",

    is_auto_accept                                  AS "Auto Accepted",
    is_suppressed                                   AS "System Supressed",
    FINAL_STATUS2                                    AS "Results",
    NULL                                            AS "Agree/Disagree (FPCR)",

    null                                     AS "HealthPlan ID",

    COALESCE(
        GROUP_CONCAT(DISTINCT LA.REVENUE_CODE),
        GROUP_CONCAT(DISTINCT LA1.REVENUE_CODE)
    )                                               AS "Revenue Code",

    COALESCE(
        GROUP_CONCAT(DISTINCT LA.cpt),
        GROUP_CONCAT(DISTINCT LA1.cpt)
    )                                               AS "Procedure Codes",

    COALESCE(
        GROUP_CONCAT(DISTINCT LA.PLACE_OF_SERVICE),
        GROUP_CONCAT(DISTINCT LA1.PLACE_OF_SERVICE)
    )                                               AS "Place of Service",

    CONDITIONAL_EVIDENCE                            AS "Condition Evidence",
    CONDITION_EVIDENCE_PG                           AS "Condition Evidence Page #",
    MEAT_EVIDENCE                                   AS "MEAT Evidence",
    MEAT_EVIDENCE_PG                                AS "MEAT Evidence Page #",
    Justification                                   AS "Justification"

FROM output_report.core_cal_hcc CJ

LEFT JOIN Claims.la_blue_claims_20251201 LA
    ON LA.MEMBER_ID = CJ.member_id
   AND dos = LA.CLAIM_DOS_BEGIN
   AND npi = LA.RENDERING_PROVIDER_NPI

LEFT JOIN CLAIMS.la_blue_cliam_p1 LA1
    ON LA1.MEMBER_ID = CJ.member_id
   AND dos = LA1.CLAIM_DOS_BEGIN
   AND npi = LA1.RENDERING_PROVIDER_NPI

LEFT JOIN CLAIMS.lablue_ma_demographics_2024_20251201 L1
    ON L1.MEMBER_ID = CJ.MEMBER_ID

LEFT JOIN CLAIMS.la_blue_demograhics_p1 L2
    ON L2.MEMBER_ID = CJ.MEMBER_ID
   WHERE V24_HCC1 IS NOT NULL OR V28_HCC1 IS NOT NULL OR V08_RX_HCC1 IS NOT NULL

GROUP BY
    CJ.member_id,
    dos,
    npi,
    diag;


    CREATE INDEX idx_corecalhcc_member_dos_npi
ON output_report.core_cal_hcc (member_id, dos, npi);




UPDATE phase1_op_final SET `Auto Accepted` = 'Y'
where Results not in ('Delete','Indeterminate') and Results = 'Suppressed' ;


with providers
as 
(
     select distinct encounter_practitioner_identifier npi,encounter_practitioner_first_name fn ,encounter_practitioner_last_name ln from patient_service.provider_details where client_code='bcbsla1')

update phase1_op_final po inner join providers p on p.npi =po.`Rendering Provider NPI` set `Rendering Provider First Name`=fn ,`Rendering Provider Last Name`=ln
where `Rendering Provider First Name` is null or `Rendering Provider Last Name` is null;
;



SELECT count(*) FROM phase1_op_final WHERE RESULTS NOT IN ('SUPPRESSED') AND `Rendering Provider NPI` is null ;
 SELECT count(*) FROM phase1_op_final WHERE RESULTS NOT IN ('SUPPRESSED') AND `System Supressed`=1;
 SELECT COUNT(*) FROM phase1_op_final WHERE RESULTS NOT IN ('SUPPRESSED','DELETE','INDETERMINATE') AND `Visit Type` IS NULL;



  update phase1_op_final set  `Rendering Provider NPI`=1871911669 WHERE RESULTS NOT IN ('SUPPRESSED') AND `Rendering Provider NPI` is null and `member id`='MDV000147491';;