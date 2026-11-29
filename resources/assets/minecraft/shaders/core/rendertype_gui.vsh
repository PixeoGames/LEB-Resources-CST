#version 150

in vec3 Position;
in vec4 Color;

uniform mat4 ModelViewMat;
uniform mat4 ProjMat;

uniform vec2 ScreenSize;

out vec4 vertexColor;
out vec4 Coords;
out vec2 position;

flat out vec2 flatCorner;
out vec2 Pos1;
out vec2 Pos2;

void main() {
    vertexColor = Color;
    
    gl_Position = ProjMat * ModelViewMat * vec4(Position, 1.0);

    Coords = vec4(-1);
    position = vec2(-1);
    Pos1 = vec2(-1);
    Pos2 = vec2(-1);
    flatCorner = vec2(-1);

    //Tooltip frame
    if (Color.r != 0 && Color.g == 0 && Color.b != 0 && ProjMat[3][0] == -1)
    {        
        int id = gl_VertexID / 4;

        int vertID = (gl_VertexID) % 4;
        const vec2[4] corners = vec2[4](vec2(0, 0), vec2(0, 1), vec2(1, 1), vec2(1, 0));
        vec2 ScrSize = 2 / vec2(ProjMat[0][0], -ProjMat[1][1]);
        vec3 Pos = Position - vec3(corners[((gl_VertexID) ) % 4] * 10 - (10 / 2.0), 0);

        Pos1 = Pos2 = vec2(0);
        if (vertID == 0) Pos1 = Pos.xy;
        if (vertID == 2) Pos2 = Pos.xy;

        Coords.xy = ScrSize;
        Coords.zw = flatCorner = corners[vertID];
        position = Pos.xy;

        if (id != 2)
            Pos.xy = vec2(0);        
    
        gl_Position = ProjMat * ModelViewMat * vec4(Pos, 1);
    }

    // Remove the dark background Minecraft draws behind open screens.
    // 1.20.4 draws it as a gradient from 0xC0101010 to 0xD0101010. Vertex colors are exact
    // here, and collapsing the quad means the fragment shader never runs for it.
    ivec4 c = ivec4(round(Color * 255.0));
    if (ProjMat[3][0] == -1.0 && c.rgb == ivec3(16) && (c.a == 192 || c.a == 208)) {
        gl_Position = vec4(2.0, 2.0, 2.0, 1.0);
    }
}
