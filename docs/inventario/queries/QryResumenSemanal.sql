SELECT Periodo,Count([id_RH]),Sum([HRealizadas]),Sum(IIf([APTO]="Apto",1,0)),Sum(IIf(Nz([HRealizadas],0)=0,1,0)) FROM [HorasCursoSemana] 
