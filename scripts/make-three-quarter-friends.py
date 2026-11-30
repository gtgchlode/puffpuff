#!/usr/bin/env python3
"""Add editable three-quarter companions; never write to the earlier pose sets.

The approved palettes and layered eyes are retained. Silhouettes, stripes and
appendages are authored for a sideways body with a face looking at the player.
Only run this on the new Three-Quarter source set; preserve later Affinity edits.
"""
from pathlib import Path
import copy
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
OLD = ROOT / 'Design/RescueFriends/Front-and-Profile/Eye-Colors/Sprites'
OUT = ROOT / 'Design/RescueFriends/Three-Quarter'
NS = 'http://www.w3.org/2000/svg'
ET.register_namespace('', NS)
INK = '#111510'


def element(parent, tag, **attributes):
    return ET.SubElement(parent, '{'+NS+'}'+tag,
                         {k.replace('_', '-'): str(v) for k, v in attributes.items()})


class Character:
    def __init__(self, name):
        self.name = name
        self.prefix = name + '-three-quarter--'
        self.old = ET.parse(OLD / (name + '-front.svg')).getroot()
        self.root = ET.Element('{'+NS+'}svg', width='600', height='600', viewBox='0 0 300 300')
        element(self.root, 'title').text = name.replace('-', ' ') + ' · three-quarter swim'
        self.root.append(copy.deepcopy(self.old.find('{*}defs')))
        self.art = element(self.root, 'g', id=self.prefix+name, stroke_linecap='round', stroke_linejoin='round')

    def joint(self, name, motion, pivot):
        return element(self.art, 'g', id=self.prefix+name, data_motion=motion, data_pivot=pivot)

    def path(self, name, d, fill='none', stroke=INK, width=3.8, group=None):
        return element(self.art if group is None else group, 'path', id=self.prefix+name,
                       d=d, fill=fill, stroke=stroke, stroke_width=width)

    def ellipse(self, name, x, y, rx, ry, fill, stroke='none', width=0, group=None):
        return element(self.art if group is None else group, 'ellipse', id=self.prefix+name,
                       cx=x, cy=y, rx=rx, ry=ry, fill=fill, stroke=stroke, stroke_width=width)

    def eye(self, side, x, y, rx, ry, group):
        source = next(g for g in self.old.findall('.//{*}g') if g.get('id', '').endswith('--'+side+'-eye'))
        white = list(source)[0]
        ox, oy, orx, ory = [float(white.get(k)) for k in ('cx', 'cy', 'rx', 'ry')]
        target = element(group, 'g', id=self.prefix+side+'-eye')
        for original in source:
            e = copy.deepcopy(original)
            e.set('id', self.prefix+original.get('id').split('--')[-1])
            # Shift the colored layers back toward the viewer, keeping the
            # established iris colors and glints rather than a profile gaze.
            inner = not original.get('id').endswith('warm-white')
            for key, value in {
                'cx': x+(float(e.get('cx'))-ox)*rx/orx-(1.2 if inner else 0),
                'cy': y+(float(e.get('cy'))-oy)*ry/ory,
                'rx': float(e.get('rx'))*rx/orx,
                'ry': float(e.get('ry'))*ry/ory,
            }.items():
                e.set(key, format(value, '.8g'))
            if e.get('stroke-width'):
                e.set('stroke-width', format(float(e.get('stroke-width'))*(rx/orx+ry/ory)/2, '.8g'))
            target.append(e)

    def save(self):
        ET.indent(self.root, space='  ')
        path = OUT / 'Sprites' / (self.name+'-three-quarter.svg')
        ET.ElementTree(self.root).write(path, encoding='utf-8', xml_declaration=True)
        return self.root


def bailey():
    c = Character('Bailey')
    tail=c.joint('tail-joint','tail','85 156')
    c.path('tail','M 89 145 C 66 145 48 121 30 127 C 22 139 24 167 31 181 C 48 188 68 165 90 167 Z','url(#orange)',group=tail)
    c.path('tail-white-band','M 35 127 Q 29 153 37 181 L 48 176 Q 42 153 48 133 Z','#FFF4D7',width=2.6,group=tail)
    c.path('tail-rays','M 53 143 L 78 155 M 52 165 L 78 157',stroke='#FFE7A0',width=2.8,group=tail)
    dorsal=c.joint('dorsal-joint','dorsal','160 113')
    c.path('dorsal-fin','M 113 122 C 112 98 129 88 145 96 Q 155 98 162 104 C 180 91 202 95 217 119 Z','url(#orange)',group=dorsal)
    c.path('dorsal-glint','M 127 107 Q 139 98 150 108 M 173 107 Q 187 103 199 111',stroke='#FFE7A0',width=3,group=dorsal)
    lower=c.joint('lower-joint','dorsal','168 202')
    c.path('lower-fin','M 148 197 C 146 217 177 234 199 205 Z','url(#orange)',group=lower)
    c.path('lower-glint','M 159 208 Q 171 218 181 216',stroke='#FFE7A0',width=3,group=lower)
    far=c.joint('far-fin-joint','far-fin','248 151')
    c.path('far-fin','M 247 142 C 270 133 283 144 278 157 C 273 169 256 174 246 161 Z','url(#orange)',group=far)
    c.path('far-fin-glint','M 266 145 Q 274 151 265 159',stroke='#FFE7A0',width=3,group=far)
    body='M 78 153 C 92 121 128 103 173 104 C 216 104 250 118 266 146 C 285 179 254 202 213 209 C 160 220 105 197 78 153 Z'
    c.path('body',body,'url(#orange)')
    c.path('belly-color','M 88 169 C 139 187 206 196 272 159 C 275 185 248 204 213 209 C 163 218 113 199 88 169 Z','#FFC66B','none',0)
    c.path('rear-white-band','M 108 119 C 119 138 116 165 105 183 L 122 195 C 139 164 136 132 129 110 Z','#FFF4D7',width=3)
    c.path('front-white-band','M 178 104 C 165 127 170 175 191 212 L 207 210 C 188 171 183 132 196 107 Z','#FFF4D7',width=3)
    c.path('body-outline',body,width=3.8)
    near=c.joint('near-fin-joint','near-fin','167 169')
    c.path('near-fin','M 164 160 C 148 150 129 162 133 176 C 138 191 159 183 176 172 Z','url(#orange)',width=3.2,group=near)
    c.path('near-fin-rays','M 141 166 L 164 168 M 142 176 L 163 171',stroke='#FFE7A0',width=2.6,group=near)
    head=c.joint('face-joint','head','220 151')
    c.eye('left',198,143,20.2,22.4,head)
    c.eye('right',240,139,16.4,19.5,head)
    c.ellipse('left-cheek',190,173,8.5,5,'#F6AB97',group=head)
    c.ellipse('right-cheek',254,166,6.5,4.3,'#F6AB97',group=head)
    c.path('smile','M 208 178 C 216 190 237 189 245 175',width=3.3,group=head)
    c.path('smile-corner','M 205 179 Q 205 175 209 174',width=2.3,group=head)
    c.path('forehead-glint','M 204 117 Q 220 116 231 121',stroke='#FFE7B3',width=3.3,group=head)
    return c.save()


def baby():
    c=Character('Baby-turtle')
    tail=c.joint('tail-joint','tail','72 184')
    c.path('tail','M 78 179 C 56 172 43 181 49 190 Q 60 198 82 193 Z','url(#mint)',group=tail)
    far=c.joint('far-flipper-joint','far-fin','196 182')
    c.path('far-flipper','M 194 174 C 218 174 235 199 224 210 C 213 219 197 202 188 187 Z','url(#mint)',group=far)
    c.path('belly','M 69 169 Q 131 163 196 175 L 198 204 C 167 222 100 216 73 198 Z','#E7EDBF')
    c.path('belly-ridges','M 91 198 Q 133 214 181 202',stroke='#A4BC8A',width=2.8)
    c.path('shell','M 64 175 C 65 135 86 104 123 96 C 158 89 188 110 201 146 Q 213 174 196 190 C 158 209 97 197 64 175 Z','url(#honey)')
    c.path('shell-plates','M 72 147 L 99 135 L 117 100 M 99 135 L 132 153 L 165 137 L 162 104 M 132 153 L 127 193 M 165 137 L 193 153 M 165 137 L 184 181',stroke='#FFE8AF',width=3.6)
    c.path('shell-rim','M 67 177 Q 129 204 194 184',stroke=INK,width=3)
    c.path('shell-shine','M 89 119 Q 102 108 114 106',stroke='#FFF0C7',width=3.5)
    back=c.joint('back-flipper-joint','back-fin','91 191')
    c.path('back-flipper','M 88 184 C 67 183 45 207 52 218 C 62 229 93 209 103 196 Z','url(#mint)',group=back)
    c.path('back-flipper-glint','M 77 198 L 62 211',stroke='#E4EFBC',width=3,group=back)
    near=c.joint('near-flipper-joint','near-fin','182 187')
    c.path('near-flipper','M 179 178 C 160 177 143 199 136 216 C 126 239 145 240 165 223 C 179 211 190 199 191 189 Z','url(#mint)',group=near)
    c.path('near-flipper-glint','M 171 194 Q 163 214 145 224',stroke='#E4EFBC',width=3,group=near)
    head=c.joint('head-joint','head','206 150')
    c.path('head','M 152 145 C 151 117 175 101 204 103 C 230 102 252 116 259 140 C 268 166 248 191 222 197 C 192 205 160 185 152 164 Q 148 153 152 145 Z','url(#mint)',width=4,group=head)
    c.eye('left',185,142,20,22,head)
    c.eye('right',228,139,16.8,19.8,head)
    c.ellipse('left-cheek',176,170,8,5,'#EDB09A',group=head)
    c.ellipse('right-cheek',243,165,6.8,4.5,'#EDB09A',group=head)
    c.path('smile','M 197 179 Q 216 196 235 175',width=3.2,group=head)
    c.path('head-glint','M 182 114 Q 198 108 211 112',stroke='#E9F1C7',width=3.5,group=head)
    return c.save()


def mama():
    c=Character('Mama-turtle')
    tail=c.joint('tail-joint','tail','63 174')
    c.path('tail','M 67 164 C 44 153 30 161 35 173 Q 43 183 66 182 Z','url(#green)',group=tail)
    far=c.joint('far-flipper-joint','far-fin','202 174')
    c.path('far-flipper','M 201 164 C 229 168 248 197 238 213 C 227 229 204 204 194 181 Z','url(#green)',group=far)
    back=c.joint('back-flipper-joint','back-fin','85 180')
    c.path('back-flipper','M 83 173 C 61 169 35 201 32 220 C 32 236 64 223 88 198 L 99 185 Z','url(#green)',group=back)
    c.path('back-flipper-glint','M 74 188 Q 60 211 44 218',stroke='#BBDDB7',width=3,group=back)
    c.path('belly','M 60 163 Q 127 155 200 169 L 197 200 C 155 220 91 202 62 184 Z','#DDEAB8')
    c.path('belly-ridges','M 79 182 Q 133 204 184 189',stroke='#97BF91',width=3)
    c.path('neck','M 184 114 L 224 116 C 221 144 219 168 198 191 L 175 184 Q 194 155 184 114 Z','url(#green)')
    c.path('neck-highlight','M 209 130 Q 209 154 198 170',stroke='#CBE1B6',width=4)
    c.path('shell','M 53 162 C 59 132 89 104 127 104 C 164 103 194 122 207 153 C 189 178 148 193 110 186 Q 78 184 53 162 Z','url(#teal)')
    c.path('shell-plates','M 70 133 L 96 142 L 91 179 M 96 142 L 135 119 L 169 140 L 157 182 M 135 119 L 130 108 M 169 140 L 198 144 M 169 140 L 195 161',stroke='#93C9AD',width=3)
    c.path('shell-rim','M 59 164 C 99 190 163 192 201 156',stroke='#B4D9B2',width=3.5)
    c.path('shell-shine','M 83 124 Q 102 113 119 114',stroke='#8ACBB0',width=3.5)
    near=c.joint('near-flipper-joint','near-fin','174 181')
    c.path('near-flipper','M 170 172 C 150 178 133 203 121 230 C 108 258 123 262 145 244 C 164 230 181 206 185 190 Q 187 177 170 172 Z','url(#green)',group=near)
    c.path('near-flipper-glint','M 168 190 Q 157 217 133 239',stroke='#BBDDB7',width=3.2,group=near)
    head=c.joint('head-joint','head','216 99')
    c.path('head','M 171 91 C 171 66 192 53 218 54 C 244 55 263 71 265 93 C 268 117 250 137 226 142 C 201 147 176 131 171 111 Q 167 102 171 91 Z','url(#green)',width=4,group=head)
    c.eye('left',201,91,17.7,19.8,head)
    c.eye('right',240,89,14.8,17.5,head)
    c.ellipse('left-cheek',191,117,7,4.6,'#E7AC97',group=head)
    c.ellipse('right-cheek',252,111,6,4,'#E7AC97',group=head)
    c.path('smile','M 211 121 Q 229 137 245 117',width=3,group=head)
    c.path('head-glint','M 197 66 Q 213 61 225 66',stroke='#C6E1BF',width=3.5,group=head)
    return c.save()


def seabiscuit():
    c=Character('Seabiscuit')
    far=c.joint('far-fin-joint','far-fin','128 166')
    c.path('far-fin','M 127 144 C 107 129 88 136 98 152 C 80 160 89 175 102 178 C 88 188 101 202 124 189 L 139 171 Z','#9BCDAF',group=far)
    c.path('far-fin-rays','M 103 148 L 125 159 M 98 166 L 126 169 M 106 184 L 127 179',stroke='#DDE9AE',width=2.7,group=far)
    c.path('body-and-curled-tail','M 140 118 C 130 137 119 146 119 165 C 118 187 132 205 141 224 C 150 245 132 245 128 259 C 123 278 143 286 159 275 C 172 267 177 255 166 249 C 156 243 146 252 150 260 C 153 264 158 262 158 257 C 161 263 154 272 146 271 C 135 269 139 260 148 252 C 169 236 187 214 187 192 C 188 169 174 148 180 127 Z','url(#gold)')
    c.path('belly','M 158 140 C 137 148 132 164 137 181 C 142 199 153 215 151 233 C 166 220 178 205 178 188 C 179 167 167 151 170 139 Z','#FFE4A0','none',0)
    c.path('belly-ridges','M 143 155 Q 154 160 172 156 M 136 170 Q 154 177 176 171 M 139 186 Q 157 194 178 186 M 146 203 Q 161 209 172 201 M 151 219 L 161 216',stroke='#DCAE66',width=2.5)
    near=c.joint('near-fin-joint','near-fin','145 170')
    c.path('near-fin','M 142 160 C 128 151 113 159 116 172 C 119 186 137 182 151 172 Z','#9BCDAF',width=3.2,group=near)
    c.path('near-fin-rays','M 124 166 L 142 168 M 126 175 L 143 171',stroke='#DDE9AE',width=2.5,group=near)
    head=c.joint('head-joint','head','169 97')
    c.path('head','M 123 86 C 125 63 142 51 166 52 C 194 53 212 73 209 97 C 218 102 231 108 236 116 C 244 129 230 138 219 134 L 192 125 C 180 141 158 144 142 131 C 126 122 119 103 123 86 Z','url(#gold)',group=head)
    c.path('crown','M 133 58 L 125 33 L 142 42 L 151 23 L 163 43 L 182 32 L 184 60 Z','#FFD16A',group=head)
    c.path('crown-glint','M 141 49 L 172 51',stroke='#FFE7A4',width=3,group=head)
    c.eye('left',151,89,17.8,20,head)
    c.eye('right',187,87,14.1,16.8,head)
    c.ellipse('left-cheek',139,115,7,4,'#EEA995',group=head)
    c.ellipse('right-cheek',199,109,5.5,3.7,'#EEA995',group=head)
    c.path('snout-warmth','M 207 108 Q 227 107 236 119 Q 238 129 225 131 L 207 123 Z','#F7B643','none',0,group=head)
    c.path('snout-tip','M 231 113 C 225 115 225 128 232 131',width=2.3,group=head)
    c.path('smile','M 207 120 Q 217 130 228 123',width=2.6,group=head)
    c.path('head-glint','M 145 64 Q 156 59 167 64',stroke='#FFE4A0',width=3,group=head)
    return c.save()


def main():
    (OUT / 'Sprites').mkdir(parents=True, exist_ok=True)
    sprites=[bailey(),baby(),mama(),seabiscuit()]
    sheet=ET.Element('{'+NS+'}svg', width='1440', height='480', viewBox='0 0 1440 480')
    element(sheet,'title').text='Reef friends · three-quarter swim poses'
    element(sheet,'rect',width=1440,height=480,fill='#E3F4E7')
    element(sheet,'text',x=48,y=50,fill='#164C50',font_family='Chalkboard SE',font_size=26).text='Three-quarter swim poses'
    labels=['Bailey','Baby Turtle','Mama Turtle','Seabiscuit']
    defs=element(sheet,'defs')
    for i,sprite in enumerate(sprites):
        # Give gradients distinct IDs so Affinity keeps each character editable.
        for gradient in sprite.find('{*}defs'):
            g=copy.deepcopy(gradient);g.set('id',f'{i}-'+g.get('id'));defs.append(g)
        group=copy.deepcopy(sprite.find('{*}g'))
        for node in group.iter():
            fill=node.get('fill','')
            if fill.startswith('url(#'): node.set('fill',fill.replace('url(#',f'url(#{i}-'))
        wrapper=element(sheet,'g',id=labels[i].replace(' ','-'),transform=f'translate({i*350+45} 95)')
        wrapper.append(group)
        element(sheet,'text',x=i*350+195,y=438,fill='#164C50',font_family='Chalkboard SE',font_size=21,text_anchor='middle').text=labels[i]
    ET.indent(sheet,space='  ')
    ET.ElementTree(sheet).write(OUT/'Reef-Friends-Three-Quarter.svg',encoding='utf-8',xml_declaration=True)
    print('Added four three-quarter sprites and an editable Affinity SVG sheet.')


if __name__ == '__main__':
    main()
