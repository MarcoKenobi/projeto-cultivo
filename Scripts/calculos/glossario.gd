class_name Glossario
extends RefCounted
## Explicações dos termos destacados no Diário (LOG)
## Reaproveita as dicas que já existem (itens e ações) sempre que possível
##
## TERMO NOVO: use _destaque("texto", "chave") no HandlerLog e responda à chave aqui

static func texto(chave : String) -> String:
	match chave:
		"buggo":
			return "Insetos parecidos com besouros, do tamanho de tatus, resistentes e territoriais.\n\"O povo os chama de Buggos. Os mais sábios, de Besouros-Couraça.\""
		"campo":
			return HandlerAtividade.ref.cartao("coletar").dica_botao
		"riacho":
			return HandlerAtividade.ref.cartao("agua").dica_botao
		"reino":
			return "Reino de Cultivo: cada reino se divide em camadas. Entre camadas se avança; entre reinos há uma Barreira.\n\"Superar é deixar para trás quem você era.\""
	
	if HandlerInventario.ITENS.has(chave):
		return HandlerInventario.ref.dica(chave)
	
	return chave
