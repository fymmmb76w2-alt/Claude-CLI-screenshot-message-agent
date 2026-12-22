// usage: osascript -l JavaScript split_pdf.js <file.pdf> <output prefix> <pages per piece>
// Writes <prefix>1.pdf, <prefix>2.pdf, ... and prints the number of pieces. Uses PDFKit, which is part of macOS.
// Reason: Claude reads a PDF of up to 10 pages directly; for a longer one it needs a tool that a Mac does not have.
ObjC.import("Quartz");
function run(argv) {
  const doc = $.PDFDocument.alloc.initWithURL($.NSURL.fileURLWithPath(argv[0]));
  if (doc.isNil() || doc.isLocked) throw new Error("the PDF cannot be opened (damaged or protected by a password)");
  const total = Number(doc.pageCount), size = Number(argv[2]);
  if (!total) throw new Error("the PDF has no pages");
  let pieces = 0;
  for (let start = 0; start < total; start += size) {
    const piece = $.PDFDocument.alloc.init;
    for (let i = start; i < Math.min(start + size, total); i++) piece.insertPageAtIndex(doc.pageAtIndex(i).copy, i - start);
    pieces++;
    if (!piece.writeToFile($(argv[1] + pieces + ".pdf"))) throw new Error("a part of the PDF could not be written");
  }
  return String(pieces);
}
