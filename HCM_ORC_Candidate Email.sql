SELECT
    c.candidate_number                                                                               AS "CandidateNumber",
    to_char(ea.date_from, 'yyyy/mm/dd')                                                              AS "DateFrom",
    to_char(ea.date_to, 'yyyy/mm/dd')                                                                AS "DateTo",
    ea.email_address                                                                                 AS "EmailAddress",
    (
        CASE
            WHEN ea.email_address_id = peo.primary_email_id THEN
                'Y'
            ELSE
                'N'
        END
    )                                                                                                AS "PrimaryEmailFlag",
    ea.email_type                                                                                    AS "EmailType",
    cimp.source_system_id                                                                            "SourceSystemID",
    cimp.source_system_owner                                                                         "SourceSystemOwner",
    trunc(from_tz(TO_TIMESTAMP(ea.last_update_date), dbtimezone) AT TIME ZONE 'America/Los_Angeles') AS "LastUpdateDate",
    ea.last_updated_by                                                                               AS "LastUpdateBy"
FROM
    per_email_addresses     ea,
    irc_candidates          c,
    per_all_people_f        peo,
    hrc_integration_key_map cimp
WHERE
        ea.person_id = c.person_id (+)
    AND ( ea.person_id = peo.person_id (+)
          AND ea.email_address_id = peo.primary_email_id (+) )
    AND ea.email_address_id = cimp.surrogate_id (+)
    AND trunc(from_tz(TO_TIMESTAMP(ea.last_update_date), dbtimezone) AT TIME ZONE 'America/Los_Angeles') = nvl(:p_upddate,
                                                                                                               trunc(from_tz(TO_TIMESTAMP
                                                                                                               (ea.last_update_date),
                                                                                                               dbtimezone) AT TIME ZONE
                                                                                                               'America/Los_Angeles')
                                                                                                               )
    AND ea.last_updated_by = nvl(:p_updby, ea.last_updated_by)
ORDER BY
    c.candidate_number