# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{13,14,15} )

inherit cmake flag-o-matic git-r3 python-single-r1

DESCRIPTION="Deep learning model optimization and deployment toolkit"
HOMEPAGE="https://docs.openvino.ai/"

EGIT_REPO_URI="https://github.com/openvinotoolkit/openvino"
EGIT_COMMIT="${PV}"


PATCHES=(
        "${FILESDIR}/${P}-install-paths.patch"
        "${FILESDIR}/${P}-node-deps.patch"
       
)


LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"

IUSE="gpu js python test"
RESTRICT="!test? ( test )"

REQUIRED_USE="python? ( ${PYTHON_REQUIRED_USE} )"

RDEPEND="
	app-arch/snappy
	dev-cpp/tbb:=
	dev-libs/pugixml
	gpu? (
		virtual/opencl
	)
	python? (
		${PYTHON_DEPS}
	)
"

DEPEND="
	${RDEPEND}
	dev-libs/flatbuffers
	gpu? (
		dev-util/opencl-headers
	)
"

BDEPEND="
	>=dev-build/cmake-3.26
	python? (
		$(python_gen_cond_dep '
			dev-python/setuptools[${PYTHON_USEDEP}]
			dev-python/wheel[${PYTHON_USEDEP}]
		')
	)
"


pkg_setup() {
        use python && python-single-r1_pkg_setup
}

src_prepare() {
        cmake_src_prepare

    # Verhindert den CMake-Export-Fehler von onnx_proto bei gebündeltem Protobuf
      sed -i \
                -e '/install(EXPORT ONNXTargets/,/)/d' \
               -e '/export(EXPORT ONNXTargets/,/)/d' \
               -e 's/EXPORT ONNXTargets //' \
               "${S}/thirdparty/onnx/onnx/CMakeLists.txt" || die

    # Multilib-Pfad (lib64) für oneDNN GPU verwenden
      sed -i 's|${ONEDNN_INSTALL_DIR}/lib/${onednn_gpu_lib}|${ONEDNN_INSTALL_DIR}/${CMAKE_INSTALL_LIBDIR}/${onednn_gpu_lib}|' \
             "${S}/src/plugins/intel_gpu/thirdparty/CMakeLists.txt" || die


       sed -i \
                -e '/install(EXPORT ONNXTargets/,/)/d' \
                -e '/export(EXPORT ONNXTargets/,/)/d' \
                -e 's/EXPORT ONNXTargets //' \
                "${S}/thirdparty/onnx/onnx/CMakeLists.txt" || die
}

src_configure() {
	# Upstream cmake forces _FORTIFY_SOURCE=2; strip portage's copy to avoid redefinition
	filter-flags '-Wp,-D_FORTIFY_SOURCE=*' '-D_FORTIFY_SOURCE=*'

	# GCC 16: false positive in std::vector move assign (broadcast.cpp etc)
	append-cxxflags -Wno-free-nonheap-object -include cstdint

	local mycmakeargs=(
		-DCMAKE_CXX_STANDARD=17
	        -DCMAKE_DISABLE_FIND_PACKAGE_ONNX=ON
                -DCMAKE_SKIP_RPATH=YES
		-DENABLE_CLANG_FORMAT=OFF
		-DENABLE_CM_FOR_GPU=OFF
		-DENABLE_INTEL_GPU=$(usex gpu ON OFF)
		-DENABLE_INTEL_NPU=OFF
		-DENABLE_NCC_STYLE=OFF
		-DENABLE_ONEDNN_FOR_GPU=$(usex gpu ON OFF)
		-DENABLE_PLUGINS_XML=ON
		-DENABLE_JS=$(usex js ON OFF)
		-DENABLE_PYTHON=$(usex python ON OFF)
		-DENABLE_SAMPLES=OFF
		-DENABLE_SNIPPETS_LIBXSMM_TPP=OFF
		-DENABLE_SYSTEM_FLATBUFFERS=ON
		-DENABLE_SYSTEM_OPENCL=$(usex gpu ON OFF)
		-DENABLE_SYSTEM_PROTOBUF=OFF
		-DENABLE_SYSTEM_ONNX=OFF
		-DENABLE_SYSTEM_PUGIXML=ON
		-DENABLE_SYSTEM_SNAPPY=ON
		-DENABLE_SYSTEM_TBB=ON
		-DENABLE_TBBBIND_2_5=OFF
		-DENABLE_TESTS=$(usex test ON OFF)
	)

	if use gpu; then
		mycmakeargs+=(
			-DOpenCL_HPP="${S}/thirdparty/ocl/clhpp_headers/include/CL/opencl.hpp"
			-DOpenCL_INCLUDE_DIR="${S}/thirdparty/ocl/cl_headers"
		)
		append-cxxflags "-isystem${S}/thirdparty/ocl/clhpp_headers/include"
	fi

	if use python; then
		mycmakeargs+=(
			-DPYTHON_EXECUTABLE="${PYTHON}"
			-DPython3_EXECUTABLE="${PYTHON}"
		)
	fi

	cmake_src_configure
}




src_install() {
	cmake_src_install

	use python && python_optimize "${ED}/usr/$(get_libdir)/${EPYTHON}/site-packages"

	sed -i '/MAP_IMPORTED_CONFIG_RELWITHDEBINFO RELEASE/d' \
		"${ED}/usr/$(get_libdir)/cmake/openvino/OpenVINOConfig.cmake" || die
}
