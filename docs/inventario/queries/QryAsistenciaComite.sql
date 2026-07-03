SELECT c.id_RH,c.ApellidosNombre,c.Area,c.Puesto,a.Periodo,IIf(a.Asistio=True,"Asistió","No asistió") FROM [tblComiteAdF],[tblAsistenciaComite] WHERE a.Periodo IS NOT NULL ORDER BY c.Area
