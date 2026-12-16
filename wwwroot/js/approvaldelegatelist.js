$(document).ready(function () {
  var myModal = new bootstrap.Modal(document.getElementById('modalAuth'));
  let adminRole = $("#adminRole").val();
  if (adminRole != '') {
    var role = [1, 91].includes(Number(adminRole));
    if (role) {
      document.getElementById("spanAdmin").style.display = "block";
    }
  }

  $.ajax({
    type: "GET",
    url: "/CTLAdmin/GetApprovalDelegateList",
    success: function (response) {
      $('#bindDataTable').DataTable({
        data: response,
        columns: [
          {
            data: 'delegator_name',
            render: function (data, type, row) {
              return `<span class="badge rounded-pill text-success me-1" onclick="javascript:EditDelegate('${row.id}','${row.delegator_empcode}','${row.delegate_empcode}','${row.start_dt_txt}','${row.end_dt_txt}','${row.remark ?? ''}','${row.is_active}');" style="cursor:pointer">[${row.delegator_empcode}] ${data ?? ''}</span>`;
            }
          },
          {
            data: 'delegate_name',
            render: function (data, type, row) {
              return `[${row.delegate_empcode}] ${data ?? ''}`;
            }
          },
          { data: 'start_dt_txt' },
          { data: 'end_dt_txt' },
          { data: 'remark' },
          {
            data: 'is_active',
            render: function (data) {
              return data ? '<span class="badge bg-success">Active</span>' : '<span class="badge bg-secondary">Inactive</span>';
            }
          },
          { data: 'create_dt_txt' }
        ]
      });
    },
    error: function (response) {
      alert(response.responseText);
    }
  });
});

$("#btnModalClose").click(function () {
  location.href = "/";
})

function toDateInputValue(txt) {
  // txt is dd/MM/yyyy from the server
  if (!txt) return '';
  let parts = txt.split('/');
  if (parts.length != 3) return '';
  return parts[2] + '-' + parts[1] + '-' + parts[0];
}

function EditDelegate(id, delegatorEmpcode, delegateEmpcode, startDtTxt, endDtTxt, remark, isActive) {
  document.getElementById("btnDelegateEdit").style.display = "block";
  document.getElementById("btnDelegateDel").style.display = "block";
  $("#DelegateId").val(id);
  $("#DelegatorEmpcode").val(delegatorEmpcode);
  $("#DelegateEmpcode").val(delegateEmpcode);
  $("#StartDt").val(toDateInputValue(startDtTxt));
  $("#EndDt").val(toDateInputValue(endDtTxt));
  $("#Remark").val(remark);
  $("#IsActive").prop('checked', isActive === 'true' || isActive === true);
}

function DeleteDelegate() {
  var id = $("#DelegateId").val();
  var delegatorEmpcode = $("#DelegatorEmpcode").val();
  var delegateEmpcode = $("#DelegateEmpcode").val();
  if (id == '') return;
  if (!confirm('❌ Confirm delete delegation "' + delegatorEmpcode + ' -> ' + delegateEmpcode + '" ❔')) return;
  $.ajax({
    url: "/CTLAdmin/DelApprovalDelegate",
    type: "DELETE",
    data: { id: id },
    success: function (response) {
      location.href = "/CTLAdmin/ApprovalDelegateList";
    },
    error: function (request, status, error) {
      alert(request.responseText);
    }
  });
}

function SaveEditDelegate() {
  var id = $("#DelegateId").val();
  var delegatorEmpcode = $("#DelegatorEmpcode").val();
  var delegateEmpcode = $("#DelegateEmpcode").val();
  var startDt = $("#StartDt").val();
  var endDt = $("#EndDt").val();
  var remark = $("#Remark").val();
  var isActive = $("#IsActive").prop('checked');
  if (id == '' || delegatorEmpcode == '' || delegateEmpcode == '' || startDt == '' || endDt == '') return;
  if (!confirm('Confirm update delegation "' + delegatorEmpcode + ' -> ' + delegateEmpcode + '" ❔')) return;
  const obj = {
    id: id,
    delegator_empcode: delegatorEmpcode,
    delegate_empcode: delegateEmpcode,
    start_dt: startDt,
    end_dt: endDt,
    remark: remark,
    is_active: isActive
  };
  $.ajax({
    url: "/CTLAdmin/SaveApprovalDelegate",
    type: "POST",
    data: obj,
    success: function (response) {
      location.href = "/CTLAdmin/ApprovalDelegateList";
    },
    error: function (request, status, error) {
      alert(request.responseText);
    }
  });
};

$("#btnSubmit").click(function () {
  var delegatorEmpcode = $("#DelegatorEmpcode").val();
  var delegateEmpcode = $("#DelegateEmpcode").val();
  var startDt = $("#StartDt").val();
  var endDt = $("#EndDt").val();
  var remark = $("#Remark").val();
  if (delegatorEmpcode == '' || delegateEmpcode == '' || startDt == '' || endDt == '') return;
  if (delegatorEmpcode == delegateEmpcode) {
    alert('Delegator and delegate must be different empcode.');
    return;
  }
  if (!confirm('Confirm add new delegation "' + delegatorEmpcode + ' -> ' + delegateEmpcode + '" ❔')) return;
  const obj = {
    delegator_empcode: delegatorEmpcode,
    delegate_empcode: delegateEmpcode,
    start_dt: startDt,
    end_dt: endDt,
    remark: remark
  };

  $.ajax({
    url: "/CTLAdmin/SaveApprovalDelegate",
    type: "POST",
    data: obj,
    success: function (response) {
      location.href = "/CTLAdmin/ApprovalDelegateList";
    },
    error: function (request, status, error) {
      alert(request.responseText);
    }
  });
});
