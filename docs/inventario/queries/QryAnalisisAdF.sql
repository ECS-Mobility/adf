SELECT f.NombreFuncion,Count(*),Round(Avg(Date()-a.FcInicio),0),Min(Date() - a.FcInicio),Max(Date() - a.FcInicio) FROM [AdF],[Funciones] WHERE a.FcFin IS NULL ORDER BY Round(Avg(Date()-a.FcInicio),0)
