CREATE OR REPLACE FUNCTION classify_alert(
  p_magnitude IN NUMBER,
  p_depth_km IN NUMBER,
  p_distance_km IN NUMBER
) RETURN VARCHAR2
AUTHID CURRENT_USER
IS
BEGIN
  RETURN seismo_pkg.classify_alert(
    p_magnitude => p_magnitude,
    p_depth_km => p_depth_km,
    p_distance_km => p_distance_km
  );
END classify_alert;
/
