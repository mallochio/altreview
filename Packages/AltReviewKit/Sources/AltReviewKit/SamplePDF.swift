import Foundation

/// Builds valid minimal synthetic PDF bytes.
enum SamplePDF {
    /// Returns a valid single-page PDF clearly marked as synthetic sample content.
    static func make(title: String) -> Data {
        let safeTitle = asciiEscape(title)
        let text = "BT /F1 16 Tf 72 720 Td (altreview synthetic sample PDF) Tj 0 -24 Td (Title: \(safeTitle)) Tj 0 -24 Td (Synthetic sample content; not a real paper.) Tj ET"
        let objects = [
            "<< /Type /Catalog /Pages 2 0 R >>",
            "<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
            "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>",
            "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>",
            "<< /Length \(text.utf8.count) >>\nstream\n\(text)\nendstream",
        ]
        return assemble(objects: objects)
    }

    /// Escapes PDF string characters and removes non-ASCII bytes.
    private static func asciiEscape(_ value: String) -> String {
        var result = ""
        for scalar in value.unicodeScalars {
            let character = Character(scalar)
            if scalar.value < 32 || scalar.value > 126 {
                result.append("?")
            } else if character == "(" || character == ")" || character == "\\" {
                result.append("\\")
                result.append(character)
            } else {
                result.append(character)
            }
        }
        return result
    }

    /// Assembles numbered PDF objects with a valid xref table.
    private static func assemble(objects: [String]) -> Data {
        var data = Data("%PDF-1.4\n".utf8)
        var offsets = [0]
        for (index, object) in objects.enumerated() {
            offsets.append(data.count)
            let entry = "\(index + 1) 0 obj\n\(object)\nendobj\n"
            data.append(Data(entry.utf8))
        }
        let xrefOffset = data.count
        let xref = buildXref(offsets: offsets)
        data.append(Data(xref.utf8))
        let trailer = "trailer\n<< /Size \(objects.count + 1) /Root 1 0 R >>\nstartxref\n\(xrefOffset)\n%%EOF\n"
        data.append(Data(trailer.utf8))
        return data
    }

    /// Builds the xref table entries.
    private static func buildXref(offsets: [Int]) -> String {
        var lines = "xref\n0 \(offsets.count)\n"
        lines.append("0000000000 65535 f \n")
        for offset in offsets.dropFirst() {
            let entry = String(format: "%010d 00000 n \n", offset)
            lines.append(entry)
        }
        return lines
    }
}
