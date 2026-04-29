SELECT DISTINCT
    c.candidate_number                                                                              "CandidateNumber",
    c.object_status                                                                                 "ObjectStatus",
    c.pref_phone_cnt_type_code                                                                      "PreferredPhoneType",
    to_char(c.availability_date, 'yyyy/mm/dd')                                                      "AvailabilityDate",
    to_char(c.search_date, 'yyyy/mm/dd')                                                            "SearchDate",
    to_char(c.cand_last_modified_date, 'yyyy/mm/dd')                                                "CandidateLastModifiedDate",
    c.added_by_flow_code                                                                            "CandidateAddedFlowCode",
    c.confirmed_flag                                                                                "ConfirmedCandidateJobApplication"
    ,
    c.visible_to_candidate_flag                                                                     "VisibletoCandidate",
    cimp.source_system_id                                                                           "SourceSystemID",
    cimp.source_system_owner                                                                        "SourceSystemOwner",
    to_char(c.creation_date, 'yyyy/mm/dd')                                                          "StartDate",
    to_char(p.date_of_birth, 'yyyy/mm/dd')                                                          "DateofBirth",
    to_char(p.date_of_death, 'yyyy/mm/dd')                                                          "DateofDeath",
    p.country_of_birth                                                                              "CountryofBirth",
    p.region_of_birth                                                                               "RegionofBirth",
    p.town_of_birth                                                                                 "TownofBirth",
    to_char(c.opt_in_mkt_emails_date, 'yyyy/mm/dd')                                                 "MarketingEmailsOptInDate",
    c.opt_in_mkt_emails_flag                                                                        "OptInforMarketingEmails",
    c.cand_pref_language_code                                                                       "CandidatePreferredLanguageCode",
    hp.source                                                                                       "Source",
    hp.medium                                                                                       "SourceMedium",
    p.category_code                                                                                 "CategoryCode",
    c.candidate_number                                                                              AS "LegacyCandidateID",
    trunc(from_tz(TO_TIMESTAMP(c.last_update_date), dbtimezone) AT TIME ZONE 'America/Los_Angeles') AS "LastUpdateDate",
    c.last_updated_by                                                                               AS "LastUpdateBy"
FROM
    irc_candidates            c,
    per_persons               p,
    per_person_secured_list_v psec,
    hrc_integration_key_map   cimp,
    hrc_sem_persons           hp
WHERE
        c.person_id = p.person_id (+)
    AND p.person_id = psec.person_id (+)
    AND p.person_id = cimp.surrogate_id (+)
    AND p.person_id = hp.person_id (+)
    AND trunc(from_tz(TO_TIMESTAMP(c.last_update_date), dbtimezone) AT TIME ZONE 'America/Los_Angeles') = nvl(:p_upddate,
                                                                                                              trunc(from_tz(TO_TIMESTAMP
                                                                                                              (c.last_update_date), dbtimezone
                                                                                                              ) AT TIME ZONE 'America/Los_Angeles'
                                                                                                              ))
    AND c.last_updated_by = nvl(:p_updby, c.last_updated_by)
ORDER BY
    c.candidate_number