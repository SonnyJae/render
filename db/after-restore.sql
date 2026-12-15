-- INSERT 백업을 넣은 뒤 자동 증가 번호를 마지막 id 다음으로 맞춘다.
SELECT setval(pg_get_serial_sequence('mc.dental_materials', 'id'), max(id)) AS last_id,
       count(*) AS rows
FROM mc.dental_materials;
