SELECT
    c.candidate_number                                                                               "CandidateNumber",
    to_char(pi.date_from, 'yyyy/mm/dd')                                                              "DateFrom",
--PI.CONTENT_ITEM_ID AS "LicenseorCertificate",
    ci.name                                                                                          AS "LicenseorCertificate",
    pi.item_text240_2                                                                                AS "CertificateNumber",
    nvl(pi.item_text30_1, pi.item_text30_4)                                                          "RenewalRequired",
    pi.item_text30_6                                                                                 "Verified",
    to_char(pi.item_date_3, 'yyyy/mm/dd')                                                            "ExpirationDate",
    to_char(pi.item_date_6, 'yyyy/mm/dd')                                                            "IssueDate",
    pi.item_text2000_1                                                                               "Establishment", --NAME ALSO AVAILABLE
    pi.attribute1                                                                                    "PrimaryCompensable",
    pi.country_code                                                                                  "Country",
    pi.state_province_code                                                                           "State",
    s.name                                                                                           "SectionContext",
    trunc(from_tz(TO_TIMESTAMP(pi.last_update_date), dbtimezone) AT TIME ZONE 'America/Los_Angeles') AS "LastUpdateDate",
    pi.last_updated_by                                                                               AS "LastUpdateBy"
FROM
    irc_candidates              c,
    (
        SELECT
            *
        FROM
            hrt_profile_items
        WHERE
                content_type_id = 103
            AND section_id IN (
                SELECT
                    section_id
                FROM
                    irc_profile_cont_sections_v pts
                WHERE
                        pts.profile_type_id = 1
                    AND pts.content_type_id = 103
                    AND pts.business_group_id = business_group_id
            )
    )                           pi, -- FROM IRC_PROFILE_CERT_ITEMS_V
    hrt_content_items_vl        ci,
    hrt_profile_typ_sections_vl s
WHERE
        pi.profile_id = c.profile_id
    AND pi.content_item_id = ci.content_item_id
    AND pi.business_group_id = ci.business_group_id
    AND pi.business_group_id = s.business_group_id (+)
    AND pi.section_id = s.section_id (+)
    AND trunc(from_tz(TO_TIMESTAMP(pi.last_update_date), dbtimezone) AT TIME ZONE 'America/Los_Angeles') = nvl(:p_upddate,
                                                                                                               trunc(from_tz(TO_TIMESTAMP
                                                                                                               (pi.last_update_date),
                                                                                                               dbtimezone) AT TIME ZONE
                                                                                                               'America/Los_Angeles')
                                                                                                               )
    AND pi.last_updated_by = nvl(:p_updby, pi.last_updated_by)
ORDER BY
    c.candidate_number