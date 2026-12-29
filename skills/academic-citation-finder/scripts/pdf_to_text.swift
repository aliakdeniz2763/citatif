import Foundation
import PDFKit

let args = CommandLine.arguments
guard args.count >= 2 else {
    fputs("Usage: pdf_to_text <pdf_path>\n", stderr)
    exit(1)
}
let url = URL(fileURLWithPath: args[1])
guard let doc = PDFDocument(url: url) else {
    fputs("Failed to open PDF: \(args[1])\n", stderr)
    exit(2)
}
for i in 0..<doc.pageCount {
    if let page = doc.page(at: i), let str = page.string {
        print("--- PAGE \(i + 1) ---")
        print(str)
    }
}
