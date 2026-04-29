SELECT
    to_char(p.effective_start_date, 'yyyy/mm/dd')                                                   AS "EffectiveStartDate",
    to_char(p.effective_end_date, 'yyyy/mm/dd')                                                     AS "EffectiveEndDate",
    c.candidate_number                                                                              AS "CandidateNumber",
    p.name_type                                                                                     AS "NameType",
    p.legislation_code                                                                              AS "LegislationCode",
    p.char_set_context                                                                              AS "CharSetContext",
    p.first_name                                                                                    AS "FirstName",
    p.last_name                                                                                     AS "LastName",
    p.middle_names                                                                                  AS "MiddleNames",
    p.suffix                                                                                        AS "Suffix",
    p.honors                                                                                        AS "Honors",
    p.known_as                                                                                      AS "KnownAs",
    p.pre_name_adjunct                                                                              AS "PreNameAdjunct",
    p.military_rank                                                                                 AS "MilitaryRank",
    p.previous_last_name                                                                            AS "PreviousLastName",
    p.title                                                                                         AS "Title",
    cimp.source_system_id                                                                           "SourceSystemID",
    cimp.source_system_owner                                                                        "SourceSystemOwner",
    trunc(from_tz(TO_TIMESTAMP(p.last_update_date), dbtimezone) AT TIME ZONE 'America/Los_Angeles') AS "LastUpdateDate",
    p.last_updated_by                                                                               AS "LastUpdateBy"
FROM
    per_person_names_f      p,
    irc_candidates          c,
    hrc_integration_key_map cimp
WHERE
        c.person_id = p.person_id
    AND p.name_type = 'GLOBAL' 
--P.PERSON_ID =:P_B_PERSON_ID
--AND SYSDATE BETWEEN P.EFFECTIVE_START_DATE AND P.EFFECTIVE_END_DATE
    AND p.person_name_id = cimp.surrogate_id (+)
    AND trunc(from_tz(TO_TIMESTAMP(p.last_update_date), dbtimezone) AT TIME ZONE 'America/Los_Angeles') = nvl(:p_upddate,
                                                                                                              trunc(from_tz(TO_TIMESTAMP
                                                                                                              (p.last_update_date), dbtimezone
                                                                                                              ) AT TIME ZONE 'America/Los_Angeles'
                                                                                                              ))
    AND p.last_updated_by = nvl(:p_updby, p.last_updated_by)
ORDER BY
    c.candidate_number