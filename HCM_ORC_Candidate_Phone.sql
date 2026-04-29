SELECT DISTINCT
    c.candidate_number                                                                              AS "CandidateNumber",
    p.phone_number                                                                                  AS "PhoneNumber",
    p.phone_type                                                                                    AS "PhoneType",
    p.country_code_number                                                                           AS "CountryCodeNumber",
    p.area_code                                                                                     AS "AreaCode",
    to_char(p.date_from, 'yyyy/mm/dd')                                                              AS "DateFrom",
    to_char(p.date_to, 'yyyy/mm/dd')                                                                AS "DateTo",
    p.extension                                                                                     AS "Extension",
    p.legislation_code                                                                              AS "LegislationCode",
    p.speed_dial_number                                                                             AS "SpeedDialNumber",
    p.validity                                                                                      AS "Validity",
    cimp.source_system_id                                                                           "SourceSystemID",
    cimp.source_system_owner                                                                        "SourceSystemOwner",
    trunc(from_tz(TO_TIMESTAMP(p.last_update_date), dbtimezone) AT TIME ZONE 'America/Los_Angeles') AS "LastUpdateDate",
    p.last_updated_by                                                                               AS "LastUpdateBy"
FROM
    per_phones              p,
    irc_candidates          c,
    hrc_integration_key_map cimp
WHERE
        c.person_id = p.person_id (+)
    AND p.phone_id = cimp.surrogate_id (+)
    AND trunc(from_tz(TO_TIMESTAMP(p.last_update_date), dbtimezone) AT TIME ZONE 'America/Los_Angeles') = nvl(:p_upddate,
                                                                                                              trunc(from_tz(TO_TIMESTAMP
                                                                                                              (p.last_update_date), dbtimezone
                                                                                                              ) AT TIME ZONE 'America/Los_Angeles'
                                                                                                              ))
    AND p.last_updated_by = nvl(:p_updby, p.last_updated_by)
ORDER BY
    c.candidate_number