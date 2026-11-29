import { AuthProvider, useAuth } from './context/AuthContext';
import { CartProvider } from './context/CartContext';
import { WishlistProvider } from './context/WishlistContext';
import './styles/wishlist.css';
import AppRouter from './routes/AppRouter';

function Storefront() {
  const { accessToken, isAuthenticated } = useAuth();
  return (
    <WishlistProvider key={isAuthenticated ? accessToken : 'guest'} isAuthenticated={isAuthenticated}>
      <AppRouter />
    </WishlistProvider>
  );
}

function App() {
  return (
    <AuthProvider>
      <CartProvider>
        <Storefront />
      </CartProvider>
    </AuthProvider>
  );
}

export default App;
