import {Notebook} from 'crossnote';
import fs from 'fs';
const dir=process.argv[2], files=process.argv.slice(3);
const nb=await Notebook.init({notebookPath:dir, config:{chromePath:process.env.CHROME, printBackground:true, globalCss:process.env.GCSS?fs.readFileSync(process.env.GCSS,'utf8'):'', enableExtendedTableSyntax:true, codeBlockTheme:'default.css', puppeteerArgs:(process.env.PARGS||'').split(' ').filter(Boolean)}});
for(const f of files){
  const p=dir+'/'+f;
  const eng=nb.getNoteMarkdownEngine(f);
  const t=Date.now();
  try{ await eng.chromeExport({fileType:'pdf', openFileAfterGenerate:false}); console.log('OK',f,Date.now()-t,'ms'); }
  catch(e){ console.log('FAIL',f,e.message); }
}
process.exit(0);
