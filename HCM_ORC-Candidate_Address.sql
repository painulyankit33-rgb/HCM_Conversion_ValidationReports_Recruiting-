SELECT DISTINCT
    to_char(p.effective_start_date, 'yyyy/mm/dd')                                                   AS "EffectiveStartDate",
    to_char(p.effective_end_date, 'yyyy/mm/dd')                                                     AS "EffectiveEndDate",
    p.address_type                                                                                  AS "AddressType",
    c.person_id                                                                                     AS "PersonId",
    c.candidate_number                                                                              AS "CandidateNumber",
    p.address_line_1                                                                                AS "AddressLine1",
    p.address_line_2                                                                                AS "AddressLine2",
    p.address_line_3                                                                                AS "AddressLine3",
    p.address_line_4                                                                                AS "AddressLine4",
    p.town_or_city                                                                                  AS "TownOrCity",
    p.region_1                                                                                      AS "Region1",
    p.region_2                                                                                      AS "Region2",
    p.region_3                                                                                      AS "Region3",
    p.country                                                                                       AS "Country",
    p.postal_code                                                                                   AS "PostalCode",
    p.long_postal_code                                                                              AS "LongPostalCode",
    cimp.source_system_id                                                                           "SourceSystemID",
    cimp.source_system_owner                                                                        "SourceSystemOwner",
    p.country                                                                                       AS "CountryCode",
    trunc(from_tz(TO_TIMESTAMP(p.last_update_date), dbtimezone) AT TIME ZONE 'America/Los_Angeles') AS "LastUpdateDate",
    p.last_updated_by                                                                               AS "LastUpdateBy"
FROM
    irc_candidate_address_v c,
    per_person_addresses_v  p,
    hrc_integration_key_map cimp
WHERE
        c.person_id = p.person_id
    AND c.address_id = p.address_id
    AND p.address_id = cimp.surrogate_id (+)
    AND trunc(from_tz(TO_TIMESTAMP(p.last_update_date), dbtimezone) AT TIME ZONE 'America/Los_Angeles') = nvl(:p_upddate,
                                                                                                              trunc(from_tz(TO_TIMESTAMP
                                                                                                              (p.last_update_date), dbtimezone
                                                                                                              ) AT TIME ZONE 'America/Los_Angeles'
                                                                                                              ))
    AND p.last_updated_by = nvl(:p_updby, p.last_updated_by)
ORDER BY
    c.person_id,
    c.candidate_number