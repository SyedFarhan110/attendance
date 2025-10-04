function doGet(e) {
  const sheet = SpreadsheetApp.openById("14zmP2IbgSb6rxJIsK0ngIXq2xjh4vU-vmcSwKtNukCs");
  const action = e.parameter.action;
  const sheetName = e.parameter.sheetName;

  try {
    if (action === "getTeachers") {
      const data = sheet.getSheetByName("Teachers").getDataRange().getValues();
      return jsonResponse({ teachers: parseData(data) });
    }

    if (action === "getStudents" && sheetName) {
      const data = sheet.getSheetByName(sheetName).getDataRange().getValues();
      return jsonResponse({ students: parseData(data) });
    }

    if (action === "getAttendanceReport") {
      const startDate = new Date(e.parameter.startDate);
      const endDate = new Date(e.parameter.endDate);
      const targetSheetName = e.parameter.sheetName;
      
      let allStudents = [];
      let attendanceData = {};
      
      // Get students from selected or all sheets
      if (targetSheetName) {
        const ws = sheet.getSheetByName(targetSheetName);
        if (ws) {
          const data = ws.getDataRange().getValues();
          allStudents = parseData(data);
        }
      } else {
        const class11Data = sheet.getSheetByName("Class_11").getDataRange().getValues();
        const class12Data = sheet.getSheetByName("Class_12").getDataRange().getValues();
        allStudents = [...parseData(class11Data), ...parseData(class12Data)];
      }
      
      // Collect months in range
      const months = [];
      const currentDate = new Date(startDate);
      while (currentDate <= endDate) {
        const monthStr = Utilities.formatDate(currentDate, Session.getScriptTimeZone(), "yyyy-MM");
        if (!months.includes(monthStr)) {
          months.push(monthStr);
        }
        currentDate.setMonth(currentDate.getMonth() + 1);
      }
      
      // Process attendance sheets
      months.forEach(month => {
        const sheetNames = targetSheetName ? [targetSheetName] : ["Class_11", "Class_12"];
        
        sheetNames.forEach(sn => {
          const attendanceSheetName = `${sn}_${month}`;
          const attendanceSheet = sheet.getSheetByName(attendanceSheetName);
          
          if (attendanceSheet) {
            const data = attendanceSheet.getDataRange().getValues();
            
            for (let i = 1; i < data.length; i++) {
              const row = data[i];
              if (row[0] && row[0] !== '') { 
                const dateObj = new Date(row[0]);
                
                if (dateObj >= startDate && dateObj <= endDate) {
                  let j = i + 1;
                  while (j < data.length && data[j][0] === '') {
                    const studentRow = data[j];
                    const rollNumber = studentRow[1];
                    const isPresent = studentRow[3] === 'Present';
                    
                    if (rollNumber) {
                      if (!attendanceData[rollNumber]) {
                        attendanceData[rollNumber] = {
                          rollNumber: rollNumber,
                          name: studentRow[2],
                          totalDays: 0,
                          presentDays: 0
                        };
                      }
                      attendanceData[rollNumber].totalDays++;
                      if (isPresent) attendanceData[rollNumber].presentDays++;
                    }
                    j++;
                  }
                }
              }
            }
          }
        });
      });
      
      return jsonResponse({ students: Object.values(attendanceData) });
    }

    if (action === "getSheetsUrl") {
      return jsonResponse({
        url: "https://docs.google.com/spreadsheets/d/14zmP2IbgSb6rxJIsK0ngIXq2xjh4vU-vmcSwKtNukCs/edit"
      });
    }

    if (action === "getDailyAttendance" && sheetName && e.parameter.date) {
      const date = e.parameter.date;
      const month = date.substring(0, 7); 
      const attendanceSheetName = `${sheetName}_${month}`;
      const attendanceSheet = sheet.getSheetByName(attendanceSheetName);
      
      if (!attendanceSheet) return jsonResponse({ students: [] });
      
      const dateObj = new Date(date);
      const formattedDate = Utilities.formatDate(dateObj, Session.getScriptTimeZone(), "MMM d, yyyy");
      
      const data = attendanceSheet.getDataRange().getValues();
      const students = [];
      
      for (let i = 1; i < data.length; i++) {
        const row = data[i];
        if (row[0] === formattedDate) {
          let j = i + 1;
          while (j < data.length && data[j][0] === '') {
            const studentRow = data[j];
            if (studentRow[1] && studentRow[2]) {
              students.push({
                rollNumber: studentRow[1],
                name: studentRow[2],
                isPresent: studentRow[3] === 'Present'
              });
            }
            j++;
          }
          break;
        }
      }
      return jsonResponse({ students });
    }

    if (action === "checkAttendance" && sheetName && e.parameter.date) {
      const date = e.parameter.date;
      const month = date.substring(0, 7); 
      const attendanceSheetName = `${sheetName}_${month}`;
      const attendanceSheet = sheet.getSheetByName(attendanceSheetName);
      
      if (!attendanceSheet) return jsonResponse({ attendanceMarked: false });
      
      const dateObj = new Date(date);
      const formattedDate = Utilities.formatDate(dateObj, Session.getScriptTimeZone(), "MMM d, yyyy");
      
      const data = attendanceSheet.getDataRange().getValues();
      const dateExists = data.some(row => row[0] === formattedDate);
      
      return jsonResponse({ attendanceMarked: dateExists });
    }

    return jsonResponse({ error: "Invalid action" });
  } catch (err) {
    return jsonResponse({ error: err.message });
  }
}

function doPost(e) {
  const body = JSON.parse(e.postData.contents);
  const sheet = SpreadsheetApp.openById("14zmP2IbgSb6rxJIsK0ngIXq2xjh4vU-vmcSwKtNukCs");
  const sheetName = body.sheetName;

  try {
    if (body.action === "submitStudentAttendance") {
      const attendanceData = body.data;
      const date = body.date;
      const month = body.month;
      const attendanceSheetName = `${sheetName}_${month}`;
      
      let attendanceSheet = sheet.getSheetByName(attendanceSheetName);
      if (!attendanceSheet) {
        attendanceSheet = sheet.insertSheet(attendanceSheetName);
        attendanceSheet.getRange(1, 1, 1, 4).setValues([['Date', 'RollNo', 'Student Name', 'Status']]);
        attendanceSheet.getRange(1, 1, 1, 4).setFontWeight('bold');
      }
      
      const dateObj = new Date(date);
      const formattedDate = Utilities.formatDate(dateObj, Session.getScriptTimeZone(), "MMM d, yyyy");
      
      const lastRow = attendanceSheet.getLastRow();
      attendanceSheet.appendRow([formattedDate, '', '', '']);
      attendanceSheet.getRange(lastRow + 1, 1, 1, 4).merge().setFontWeight('bold');
      
      attendanceData.forEach(student => {
        attendanceSheet.appendRow(['', student.rollNumber || '', student.name || '', student.isPresent ? 'Present' : 'Absent']);
      });
      
      return jsonResponse({ success: true, message: "Attendance saved successfully" });
    }

    if (body.action === "submitTeacherAttendance") {
      const attendanceData = body.data;
      const date = body.date;
      const month = body.month;
      const attendanceSheetName = `Teachers_${month}`;
      
      let attendanceSheet = sheet.getSheetByName(attendanceSheetName);
      if (!attendanceSheet) {
        attendanceSheet = sheet.insertSheet(attendanceSheetName);
        attendanceSheet.getRange(1, 1, 1, 4).setValues([['Date', 'RollNo', 'Teacher Name', 'Status']]);
        attendanceSheet.getRange(1, 1, 1, 4).setFontWeight('bold');
      }
      
      const dateObj = new Date(date);
      const formattedDate = Utilities.formatDate(dateObj, Session.getScriptTimeZone(), "MMM d, yyyy");
      
      const lastRow = attendanceSheet.getLastRow();
      attendanceSheet.appendRow([formattedDate, '', '', '']);
      attendanceSheet.getRange(lastRow + 1, 1, 1, 4).merge().setFontWeight('bold');
      
      attendanceData.forEach(teacher => {
        attendanceSheet.appendRow(['', teacher.rollNumber || '', teacher.name || '', teacher.isPresent ? 'Present' : 'Absent']);
      });
      
      return jsonResponse({ success: true, message: "Teacher attendance saved successfully" });
    }

    return jsonResponse({ success: false, error: "Invalid action" });
  } catch (err) {
    return jsonResponse({ success: false, error: err.message });
  }
}

function parseData(data) {
  const headers = data[0];
  const rows = [];
  for (let i = 1; i < data.length; i++) {
    const row = {};
    for (let j = 0; j < headers.length; j++) {
      row[headers[j]] = data[i][j];
    }
    rows.push(row);
  }
  return rows;
}

function jsonResponse(obj) {
  return ContentService.createTextOutput(JSON.stringify(obj))
    .setMimeType(ContentService.MimeType.JSON);
}
