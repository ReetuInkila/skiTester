import Foundation

/// Builds the Excel export: one row per pair, best first, with the same columns and
/// cell formats as the season sheets in Sukset.xlsx, so rows can be pasted there as is.
enum ResultsWorkbook {

    private enum Cell {
        case number(Double)
        case date(Date)
        case text(String)
        /// Text cell format ("@"), used for ski numbers as in Sukset.xlsx.
        case identifier(String)
    }

    /// `ranking` holds average times in seconds, best first. Diff is the gap to the
    /// best pair in seconds, to the millisecond.
    static func data(ranking: [(name: String, time: Double)], settings: SettingsData?, date: Date) -> Data {
        let best = ranking.first?.time ?? 0
        var rows: [[Cell]] = [
            ["Datetime", "Ski Number", "Diff", "Temperature", "Snow condition", "Track Condition"].map { .text($0) }
        ]
        for pair in ranking {
            rows.append([
                .date(date),
                .identifier(pair.name),
                .number(((pair.time - best) * 1000).rounded() / 1000),
                settings.map { .number(Double($0.temperature)) } ?? .text(""),
                .text(settings?.snowQuality ?? ""),
                .text(settings?.baseHardness ?? ""),
            ])
        }
        return zip([
            ("[Content_Types].xml", contentTypes),
            ("_rels/.rels", rootRels),
            ("xl/workbook.xml", workbook),
            ("xl/_rels/workbook.xml.rels", workbookRels),
            ("xl/styles.xml", styles),
            ("xl/worksheets/sheet1.xml", sheet(rows)),
        ])
    }

    // MARK: - Worksheet

    private static func sheet(_ rows: [[Cell]]) -> String {
        let body = rows.enumerated().map { r, cells in
            let xml = cells.enumerated().map { c, cell in
                xmlCell(cell, ref: "\(Character(UnicodeScalar(UInt8(65 + c))))\(r + 1)")
            }.joined()
            return "<row r=\"\(r + 1)\">\(xml)</row>"
        }.joined()
        return xmlHeader + """
        <worksheet xmlns="\(mainNS)"><cols><col min="1" max="6" width="17" customWidth="1"/></cols>\
        <sheetData>\(body)</sheetData></worksheet>
        """
    }

    /// `s` is an index to `cellXfs` in `styles`.
    private static func xmlCell(_ cell: Cell, ref: String) -> String {
        func inline(_ text: String, style: Int) -> String {
            "<c r=\"\(ref)\" s=\"\(style)\" t=\"inlineStr\"><is><t xml:space=\"preserve\">\(escape(text))</t></is></c>"
        }
        switch cell {
        case .number(let value):
            return "<c r=\"\(ref)\" s=\"1\"><v>\(String(format: "%g", value))</v></c>"
        case .date(let date):
            return "<c r=\"\(ref)\" s=\"2\"><v>\(serial(date))</v></c>"
        case .text(let text):
            return text.isEmpty ? "" : inline(text, style: 1)
        case .identifier(let text):
            return inline(text, style: 3)
        }
    }

    /// Excel day number in local time, to the minute (25569 = 1.1.1970).
    private static func serial(_ date: Date) -> Double {
        let local = date.timeIntervalSince1970 + Double(TimeZone.current.secondsFromGMT(for: date))
        return (local / 60).rounded(.down) / 1440 + 25569
    }

    private static func escape(_ text: String) -> String {
        text.replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
    }

    // MARK: - Fixed parts

    private static let xmlHeader = "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>\n"
    private static let mainNS = "http://schemas.openxmlformats.org/spreadsheetml/2006/main"
    private static let relNS = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"
    private static let packageNS = "http://schemas.openxmlformats.org/package/2006"

    private static let contentTypes = xmlHeader + """
    <Types xmlns="\(packageNS)/content-types">\
    <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>\
    <Default Extension="xml" ContentType="application/xml"/>\
    <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>\
    <Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>\
    <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>\
    </Types>
    """

    private static let rootRels = xmlHeader + """
    <Relationships xmlns="\(packageNS)/relationships">\
    <Relationship Id="rId1" Type="\(relNS)/officeDocument" Target="xl/workbook.xml"/></Relationships>
    """

    private static let workbook = xmlHeader + """
    <workbook xmlns="\(mainNS)" xmlns:r="\(relNS)">\
    <sheets><sheet name="Tulokset" sheetId="1" r:id="rId1"/></sheets></workbook>
    """

    private static let workbookRels = xmlHeader + """
    <Relationships xmlns="\(packageNS)/relationships">\
    <Relationship Id="rId1" Type="\(relNS)/worksheet" Target="worksheets/sheet1.xml"/>\
    <Relationship Id="rId2" Type="\(relNS)/styles" Target="styles.xml"/></Relationships>
    """

    /// cellXfs: 0 default, 1 general, 2 date and time, 3 text; 1–3 right-aligned as in Sukset.xlsx.
    private static let styles = xmlHeader + """
    <styleSheet xmlns="\(mainNS)">\
    <fonts count="1"><font><sz val="12"/><name val="Aptos Narrow"/></font></fonts>\
    <fills count="2"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill></fills>\
    <borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>\
    <cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>\
    <cellXfs count="4"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>\
    \([0, 22, 49].map { "<xf numFmtId=\"\($0)\" fontId=\"0\" fillId=\"0\" borderId=\"0\" xfId=\"0\" applyNumberFormat=\"1\" applyAlignment=\"1\"><alignment horizontal=\"right\"/></xf>" }.joined())\
    </cellXfs></styleSheet>
    """

    // MARK: - ZIP container

    /// An .xlsx file is a ZIP archive; entries are stored uncompressed.
    private static func zip(_ files: [(path: String, content: String)]) -> Data {
        var archive = Data()
        var directory = Data()

        func le16(_ value: Int) -> Data { withUnsafeBytes(of: UInt16(value).littleEndian) { Data($0) } }
        func le32(_ value: UInt32) -> Data { withUnsafeBytes(of: value.littleEndian) { Data($0) } }

        for file in files {
            let name = Data(file.path.utf8)
            let content = Data(file.content.utf8)
            let offset = UInt32(archive.count)

            // Version 2.0, no flags, stored, 1.1.1980 00:00; shared by both headers.
            var info = le16(20) + le16(0) + le16(0) + le16(0) + le16(0x21)
            info += le32(crc32(content)) + le32(UInt32(content.count)) + le32(UInt32(content.count))
            info += le16(name.count) + le16(0)

            archive += le32(0x0403_4b50) + info + name + content
            // Comment length, disk, internal and external attributes, offset.
            directory += le32(0x0201_4b50) + le16(20) + info
            directory += le16(0) + le16(0) + le16(0) + le32(0) + le32(offset) + name
        }

        let directoryOffset = UInt32(archive.count)
        archive += directory
        archive += le32(0x0605_4b50) + le16(0) + le16(0) + le16(files.count) + le16(files.count)
        archive += le32(UInt32(directory.count)) + le32(directoryOffset) + le16(0)
        return archive
    }

    private static func crc32(_ data: Data) -> UInt32 {
        var crc: UInt32 = 0xffff_ffff
        for byte in data {
            crc ^= UInt32(byte)
            for _ in 0..<8 {
                crc = crc & 1 == 1 ? (crc >> 1) ^ 0xedb8_8320 : crc >> 1
            }
        }
        return ~crc
    }
}
