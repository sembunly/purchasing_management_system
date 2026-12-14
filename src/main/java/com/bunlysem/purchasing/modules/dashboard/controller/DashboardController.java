package com.bunlysem.purchasing.modules.dashboard.controller;

import com.bunlysem.purchasing.modules.dashboard.service.DashboardService;
import org.springframework.stereotype.Controller;
import org.springframework.http.MediaType;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ResponseBody;

@Controller
public class DashboardController {
    private final DashboardService dashboardService;

    public DashboardController(DashboardService dashboardService) { this.dashboardService = dashboardService; }

    @GetMapping(value = {"/dashboard", "/dashboard/index"}, produces = MediaType.TEXT_HTML_VALUE)
    @PreAuthorize("@permissionService.hasPermission(authentication, 'DASHBOARD', 'VIEW')")
    String dashboard(Model model) {
        model.addAttribute("activeCode", "DASHBOARD");
        model.addAttribute("totals", dashboardService.totals());
        model.addAttribute("requestStatuses", dashboardService.requestStatuses());
        model.addAttribute("departmentSpend", dashboardService.departmentSpend());
        model.addAttribute("recentActivity", dashboardService.recentActivity());

        return "dashboard/index";
    }

    /** The same dashboard URL returns JSON when requested by the page's AJAX refresh. */
    @GetMapping(value = {"/dashboard", "/dashboard/index"}, produces = MediaType.APPLICATION_JSON_VALUE)
    @ResponseBody
    @PreAuthorize("@permissionService.hasPermission(authentication, 'DASHBOARD', 'VIEW')")
    DashboardData dashboardData() {
        return new DashboardData(
            dashboardService.totals(),
            dashboardService.requestStatuses(),
            dashboardService.departmentSpend(),
            dashboardService.recentActivity());
    }

    record DashboardData(
        DashboardService.Totals totals,
        java.util.List<DashboardService.StatusCount> requestStatuses,
        java.util.List<DashboardService.DepartmentSpend> departmentSpend,
        java.util.List<DashboardService.Activity> recentActivity) { }
}
