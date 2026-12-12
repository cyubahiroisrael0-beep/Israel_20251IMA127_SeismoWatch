-- Phase VII: add a per-row explanation for records rejected by automated processing.
-- Safe to run against both a new schema and an existing Phase VI schema.
DECLARE
  v_column_count NUMBER;
BEGIN
  SELECT COUNT(*)
    INTO v_column_count
    FROM user_tab_columns
   WHERE table_name = 'EVENT_STAGING'
     AND column_name = 'REJECTION_REASON';

  IF v_column_count = 0 THEN
    EXECUTE IMMEDIATE 'ALTER TABLE event_staging ADD rejection_reason VARCHAR2(400)';
  END IF;
END;
/
