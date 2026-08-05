shader_type canvas_item;

uniform float tempo;
uniform float intensidade = 0.02;
uniform float velocidade = 6.0;

void vertex() {
	// UV.x vai de 0 (esquerda) até 1 (direita)
	float influencia = UV.x; 
	
	// movimento ondulado
	float onda = sin(TIME * velocidade + UV.x * 10.0);
	
	// aplica mais na cauda (direita)
	VERTEX.y += onda * influencia * intensidade * 100.0;
}
