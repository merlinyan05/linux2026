"""Render the Experiment 3 Markdown report with code and terminal screenshots."""
from pathlib import Path
from html import escape
import re
from PIL import Image as PILImage
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, Flowable, KeepTogether, PageBreak
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib import colors
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont

ROOT = Path(__file__).resolve().parent
WIDTH = 483
pdfmetrics.registerFont(TTFont('CJK','/System/Library/Fonts/Supplemental/Arial Unicode.ttf'))
STYLES = {
    'body': ParagraphStyle('body',fontName='CJK',fontSize=10,leading=16,spaceAfter=8,wordWrap='CJK'),
    'title': ParagraphStyle('title',fontName='CJK',fontSize=22,leading=30,spaceAfter=20),
    'heading': ParagraphStyle('heading',fontName='CJK',fontSize=16,leading=24,spaceBefore=16,spaceAfter=12,keepWithNext=True),
    'code': ParagraphStyle('code',fontName='CJK',fontSize=8.2,leading=10.5,wordWrap='CJK'),
    'cell': ParagraphStyle('cell',fontName='CJK',fontSize=9,leading=14,wordWrap='CJK'),
    'caption': ParagraphStyle('caption',fontName='CJK',fontSize=9,leading=14,spaceBefore=8,spaceAfter=6),
    'source': ParagraphStyle('source',fontName='CJK',fontSize=10,leading=16,spaceAfter=8,keepWithNext=True),
}

def inline(text):
    return ''.join('<font color="#285475">'+escape(p[1:-1],quote=False)+'</font>'
                   if p.startswith('`') and p.endswith('`') else escape(p,quote=False)
                   for p in re.split(r'(`[^`]+`)',text))

class Screenshot(Flowable):
    def __init__(self,path):
        super().__init__()
        self.path = str(path)
        self.iw,self.ih = PILImage.open(path).size
        self.x, self.y = 100, 124
        self.w, self.h = {
            '01-build.jpg': (1520, 690),
            '02-programs.jpg': (1160, 1090),
        }[path.name]
        self.width,self.height = WIDTH,WIDTH*self.h/self.w
    def draw(self):
        c=self.canv
        c.saveState()
        p=c.beginPath()
        p.rect(0,0,self.width,self.height)
        c.clipPath(p,stroke=0,fill=0)
        c.scale(WIDTH/self.w,WIDTH/self.w)
        c.drawImage(self.path,-self.x,self.h+self.y-self.ih,width=self.iw,height=self.ih)
        c.restoreState()

def footer(c,doc):
    c.setFont('CJK',8)
    c.setFillColor(colors.HexColor('#64748b'))
    c.drawString(56,27,'Q24010224 俞晓言 | Experiment 3')
    c.drawRightString(539,27,str(doc.page))

def main():
    lines=(ROOT/'实验报告.md').read_text().splitlines()
    story=[]
    i=0
    while i<len(lines):
        line=lines[i]
        if not line.strip():
            i+=1
            continue
        if line.startswith('# '):
            story.append(Paragraph(inline(line[2:]),STYLES['title']))
        elif line.startswith('## '):
            if line.startswith('## 附录'):
                story.append(PageBreak())
            story.append(Paragraph(inline(line[3:]),STYLES['heading']))
        elif line.startswith('```'):
            block=[]
            i+=1
            while i<len(lines) and not lines[i].startswith('```'):
                text=escape(lines[i].expandtabs(4),quote=False).replace(' ','&#160;') or '&#160;'
                block.append([Paragraph(text,STYLES['code'])])
                i+=1
            table=Table(block,colWidths=[WIDTH])
            table.setStyle(TableStyle([('BACKGROUND',(0,0),(-1,-1),colors.HexColor('#f1f5f9')),('VALIGN',(0,0),(-1,-1),'TOP'),('LEFTPADDING',(0,0),(-1,-1),9),('RIGHTPADDING',(0,0),(-1,-1),9),('TOPPADDING',(0,0),(-1,-1),0.5),('BOTTOMPADDING',(0,0),(-1,-1),0.5)]))
            prefix=[]
            if story and isinstance(story[-1],Paragraph) and story[-1].style.name=='source':
                prefix.insert(0,story.pop())
                if story and isinstance(story[-1],Paragraph) and story[-1].style.name=='heading':
                    prefix.insert(0,story.pop())
            story.append(KeepTogether(prefix+[table,Spacer(1,10)]))
        elif line.startswith('|'):
            rows=[]
            while i<len(lines) and lines[i].startswith('|'):
                cells=[c.strip() for c in lines[i].strip('|').split('|')]
                if not all(re.fullmatch(r'[-: ]+',c) for c in cells):
                    rows.append([Paragraph(inline(c),STYLES['cell']) for c in cells])
                i+=1
            i-=1
            widths=[125,175,183] if len(rows[0])==3 else [WIDTH/len(rows[0])]*len(rows[0])
            table=Table(rows,colWidths=widths,repeatRows=1)
            table.setStyle(TableStyle([('BACKGROUND',(0,0),(-1,0),colors.HexColor('#e5edf5')),('GRID',(0,0),(-1,-1),.35,colors.HexColor('#cbd5e1')),('VALIGN',(0,0),(-1,-1),'TOP'),('TOPPADDING',(0,0),(-1,-1),6),('BOTTOMPADDING',(0,0),(-1,-1),6)]))
            story.extend([table,Spacer(1,10)])
        elif line.startswith('!['):
            label,path=re.match(r'!\[(.*?)\]\((.*?)\)',line).groups()
            story.append(KeepTogether([Paragraph(inline(label),STYLES['caption']),Screenshot(ROOT/path),Spacer(1,10)]))
        else:
            text='• '+line[2:] if line.startswith('- ') else line
            story.append(Paragraph(inline(text),STYLES['source' if line.startswith('源码：') else 'body']))
        i+=1
    output=ROOT/'Experiment3-Q24010224-俞晓言-实验报告.pdf'
    SimpleDocTemplate(str(output),pagesize=(595.28,841.89),leftMargin=56,rightMargin=56,topMargin=45,bottomMargin=45,title='Experiment 3 · C 程序设计实验',author='俞晓言 Q24010224').build(story,onFirstPage=footer,onLaterPages=footer)
    print(output)

if __name__=='__main__':
    main()
