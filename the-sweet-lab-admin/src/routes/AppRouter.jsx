import { BrowserRouter, Route, Routes } from 'react-router-dom';
import ProtectedRoute from '../components/common/ProtectedRoute';
import AdminLoginPage from '../pages/AdminLoginPage';
import BrandsManagePage from '../pages/BrandsManagePage';
import CategoriesManagePage from '../pages/CategoriesManagePage';
import DashboardPage from '../pages/DashboardPage';
import NotFoundPage from '../pages/NotFoundPage';
import OrderDetailManagePage from '../pages/OrderDetailManagePage';
import OrdersManagePage from '../pages/OrdersManagePage';
import ProductFormPage from '../pages/ProductFormPage';
import ProductsManagePage from '../pages/ProductsManagePage';
import UsersManagePage from '../pages/UsersManagePage';
import FlashSalesManagePage from '../pages/FlashSalesManagePage';
import VouchersManagePage from '../pages/VouchersManagePage';
import ReviewsManagePage from '../pages/ReviewsManagePage';

function AppRouter() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/flash-sales/new" element={<ProtectedRoute><FlashSalesManagePage /></ProtectedRoute>} />
        <Route path="/flash-sales/:id" element={<ProtectedRoute><FlashSalesManagePage /></ProtectedRoute>} />
        <Route path="/flash-sales/:id/edit" element={<ProtectedRoute><FlashSalesManagePage /></ProtectedRoute>} />
        <Route path="/vouchers/new" element={<ProtectedRoute><VouchersManagePage /></ProtectedRoute>} />
        <Route path="/vouchers/:id" element={<ProtectedRoute><VouchersManagePage /></ProtectedRoute>} />
        <Route path="/vouchers/:id/edit" element={<ProtectedRoute><VouchersManagePage /></ProtectedRoute>} />

        <Route path="/login" element={<AdminLoginPage />} />

        <Route
          path="/"
          element={
            <ProtectedRoute>
              <DashboardPage />
            </ProtectedRoute>
          }
        />

        <Route
          path="/products"
          element={
            <ProtectedRoute>
              <ProductsManagePage />
            </ProtectedRoute>
          }
        />

        <Route
          path="/products/new"
          element={
            <ProtectedRoute>
              <ProductFormPage />
            </ProtectedRoute>
          }
        />

        <Route
          path="/products/:id/edit"
          element={
            <ProtectedRoute>
              <ProductFormPage />
            </ProtectedRoute>
          }
        />

        <Route
          path="/categories"
          element={
            <ProtectedRoute>
              <CategoriesManagePage />
            </ProtectedRoute>
          }
        />

        <Route
          path="/brands"
          element={
            <ProtectedRoute>
              <BrandsManagePage />
            </ProtectedRoute>
          }
        />

        <Route
          path="/orders"
          element={
            <ProtectedRoute>
              <OrdersManagePage />
            </ProtectedRoute>
          }
        />
        <Route
          path="/orders/:id"
          element={
            <ProtectedRoute>
              <OrderDetailManagePage />
            </ProtectedRoute>
          }
        />
        <Route
          path="/users"
          element={
            <ProtectedRoute>
              <UsersManagePage />
            </ProtectedRoute>
          }
        />

        <Route
          path="/vouchers"
          element={
            <ProtectedRoute>
              <VouchersManagePage />
            </ProtectedRoute>
          }
        />

        <Route
          path="/flash-sales"
          element={
            <ProtectedRoute>
              <FlashSalesManagePage />
            </ProtectedRoute>
          }
        />

        <Route
          path="/reviews"
          element={
            <ProtectedRoute>
              <ReviewsManagePage />
            </ProtectedRoute>
          }
        />

        <Route
          path="*"
          element={
            <ProtectedRoute>
              <NotFoundPage />
            </ProtectedRoute>
          }
        />
      </Routes>
    </BrowserRouter>
  );
}

export default AppRouter;