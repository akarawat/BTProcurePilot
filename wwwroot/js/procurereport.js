$(document).ready(function () {

  // Default range = current year; the table, export and (later) summary cards all follow it.
  var yr = new Date().getFullYear();
  $('#filterFrom').val(yr + '-01-01');
  $('#filterTo').val(yr + '-12-31');

  $('#bindDataTable').DataTable({
    ajax: {
      url: '/CTLAdmin/GetAllPRData',
      data: function () {
        return { dt_st: $('#filterFrom').val(), dt_en: $('#filterTo').val() };
      },
      dataSrc: function (json) {
        //console.log("Full JSON Response:", json); // This works perfectly here
        return json.data;
      }
    },
    order: [[0, 'desc']],
    pageLength: 20,
    columns: [
      { data: 'create_dt', visible: false },
      { data: 'create_dt_txt' },
      {
        data: 'prno',
        render: function (data, type, row) {
          let rfq_prefix = row.purpose_type == 3 ? "(RFQ)" : "";
          let proj_prefix = (row.projectno && row.projectno.length >= 3) ? "(P)" : "";
          let revision_txt = row.revision_no > 0 ? ` <span class="text-danger">[Rev:${row.revision_no}]</span>` : "";
          return `<span class="badge rounded-pill text-success me-1" onclick="javascript:OpenDetail('${row.prno}');" style="cursor:pointer">${rfq_prefix}${proj_prefix}${data}</span>${revision_txt}`;
        }
      },
      {
        data: 'prstatus_txt',
        render: function (data, type, row) {
          return data == "Submited" ? "Pending" : data;
        }
      },

      // --- FIXED SECTION BELOW ---
      { data: 'appEmp_txt' },      // Added 'data:'
      { data: 'appEmp2_txt' },     // Added 'data:'
      { data: 'countFlag_txt' },   // Added 'data:'
      { data: 'authEmp_txt' },     // Added 'data:'
      
      {
        data: 'total_disc',
        render: function (data, type, row) {
          if (type === 'display' && data != null) {
            // Converts 1250.5 to "1,250.50"
            return parseFloat(data).toLocaleString('en-US', {
              minimumFractionDigits: 2,
              maximumFractionDigits: 2
            });
          }
          return data;
        }
      },
      {
        data: 'total_exp',
        render: function (data, type, row) {
          if (type === 'display' && data != null) {
            // Converts 1250.5 to "1,250.50"
            return parseFloat(data).toLocaleString('en-US', {
              minimumFractionDigits: 2,
              maximumFractionDigits: 2
            });
          }
          return data;
        }
      },
      { data: 'prcurrency' },       // Added 'data:'
      // ---------------------------

      { data: 'projectno' },
      {
        data: 'empcode_txt',
        render: function (data, type, row) {
          return `${data} [${row.reqDepCode}]`;
        }
      },
      { data: 'pr_reason' },
      { data: 'approx_dt_txt' },
      { data: 'update_dt_txt' },
      { data: 'pr_recvdt_txt' },
      { data: 'pr_recvpono' }
    ]
  });
   
  $('#btnLoadRange').on('click', function () {
    if (!$('#filterFrom').val() || !$('#filterTo').val() || $('#filterFrom').val() > $('#filterTo').val()) {
      alert('Please select a valid date range (From <= To).');
      return;
    }
    $('#bindDataTable').DataTable().ajax.reload();
    loadCards();
  });

  $("#id_lbl_submited").html("USER <br/> SUBMITED ");
  $("#id_lbl_inprocess").html("APPROVAL INPROCESS ");
  $("#id_lbl_procure_rec").html("PROCUREMENT RECEIVED ");


  $("#id_lbl_all_pr").html("PR. INCOMPLETE");
  $("#id_lbl_completed").html("PR. COMPLETED");
  $("#id_lbl_rfq").html("ALL RFQ. ");
  let lbl_perc = 0;
  lbl_perc = ($("#id_completed").html() / $("#id_all_pr").html()) * 100;
  $("#lbl_perc").html(formatNumberPrn(lbl_perc, 2) + " % 🚀");

});
function loadCards() {
  $.get('/CTLAdmin/GetProcureRPTCards', { dt_st: $('#filterFrom').val(), dt_en: $('#filterTo').val() }, function (d) {
    $('#id_all_pr').text(d.all_pr);
    $('#id_completed').text(d.completed);
    $('#id_rfq').text(d.rfqcount + ' / ' + d.rfqcount_quo);
    $('#id_procure_rec').text(d.procure_rec);
    var perc = d.all_pr > 0 ? (d.completed / d.all_pr) * 100 : 0;
    $('#lbl_perc').html(formatNumberPrn(perc, 2) + ' % 🚀');
  });
}
function OpenDetail(prno) {
  location.href = "/CTLAdmin/PRApproval?docno=" + prno;
}

// Toggle full screen
document.getElementById("toggleFullscreenBtn").addEventListener("click", function () {
  const isFull = localStorage.getItem("isFullscreen") === "true";
  localStorage.setItem("isFullscreen", (!isFull).toString());
  // Reload เพื่อใช้ Razor Layout ใหม่
  window.location.href = "?fullscreen=" + isFull;

});

function formatNumberPrn(number) {
  return number.toLocaleString('en-US', {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
  });
}

document.getElementById("btnExport").addEventListener("click", async () => {
  if (confirm("ยืนยันการ Export ข้อมูล")) {
    await exportToExcel();
  }
});
function formatDateTime(date) {
  const pad = (num) => num.toString().padStart(2, '0');

  const day = pad(date.getDate());
  const month = pad(date.getMonth() + 1);
  const year = date.getFullYear();
  const hours = pad(date.getHours());
  const minutes = pad(date.getMinutes());
  const seconds = pad(date.getSeconds());

  return `${day}-${month}-${year} ${hours}${minutes}${seconds}`;
}
async function exportToExcel() {
  const formattedDateTime = formatDateTime(new Date());
  let emp_code = 'Procurement';

  const response = await fetch(`/CTLAdmin/GetAllPRData?dt_st=${$('#filterFrom').val()}&dt_en=${$('#filterTo').val()}`);
  if (!response.ok) {
    alert("Export failed.");
    return;
  }

  const result = await response.json();
  const data = result.data;           // ✅ ดึงข้อมูล
  if (result.data.length == 0) {
    return;
  }

  // กำหนดแถวส่วนหัวเอง $("#start_dt").val(), $("#end_dt").val()
  const customHeaderRows = [
    [`Export By: ${emp_code}`],                // Row 1
    [`Date : ${formattedDateTime}`],               // Row 2
    [`PR create: ${$('#filterFrom').val()} to ${$('#filterTo').val()}`]     // Row 3
  ];

  const headerRow = [
    "Req. Date",
    "PR No.",
    "PR Status",

    "Approval 1",
    "Approval 2",
    "MGR.",
    "MD.",

    "Total Discount",
    "Total",
    "Currency",
    "Proj No.",
    "Emp. Req.",

    "Reason",
    "Approx Date",
    "Update Date",
    "Procure Recv.",
    "PO. No."
  ];

  //-> preprocess
  const formattedPRNo = (row) => {
    let rfq = row.purpose_type == 3 ? "(RFQ)" : "";
    let proj = (row.projectno && row.projectno.length >= 3) ? "(P)" : "";
    let revision = row.revision_no > 0 ? ` [Rev:${row.revision_no}]` : "";
    return `${rfq}${proj}${row.prno}${revision}`;
  };
  const formattedTotalExp = (row) => {
    return parseFloat(row.total_exp).toLocaleString('en-US', {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    });
  };
  const formattedEmpTxt = (row) => {
    return `${row.empcode_txt} [${row.reqDepCode}]`;
  };

  const dataRows = data.map(row => [
    row.create_dt_txt,
    formattedPRNo(row), 
    row.prstatus_txt,

    row.appEmp_txt,
    row.appEmp2_txt,
    row.countFlag_txt,
    row.authEmp_txt,

    row.total_disc,
    formattedTotalExp(row),
    row.prcurrency,
    row.projectno,
    formattedEmpTxt(row),

    row.pr_reason,
    row.approx_dt_txt,
    row.update_dt_txt,
    row.pr_recvdt_txt,
    row.pr_recvpono
  ]);
  // * กรณี อยากใส่ท้ายเอกสาร
  /*
  // ✅ คำนวณรวม mas_qty
  const totalQty = dataRows.reduce((sum, row) => sum + (parseFloat(row.mas_qty) || 0), 0);
  // ✅ แถว Total
  const totalRow = ["", "", "Total", totalQty, "", ""];
  */
  // ✅ แถว Total
  const totalRow = ["", "", "Total", dataRows.length, "รายการ", ""];

  // รวมทั้งหมด
  const finalSheetData = [
    ...customHeaderRows,
    headerRow,
    ...dataRows,
    totalRow  // ✅ ใส่ท้ายสุด
  ];

  // สร้าง worksheet
  const worksheet = XLSX.utils.aoa_to_sheet(finalSheetData);

  // สร้าง workbook
  const workbook = XLSX.utils.book_new();
  XLSX.utils.book_append_sheet(workbook, worksheet, "PR Report");

  // บันทึกเป็นไฟล์ Excel
  XLSX.writeFile(workbook, `Procure PR Report ${formattedDateTime}.xlsx`);

}
